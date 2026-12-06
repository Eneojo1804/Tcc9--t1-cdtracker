
import { formatEther } from "ethers";
import {
  charityContract,
  provider,
} from "@/lib/server/blockchain";
import { prisma } from "@/lib/prisma";

const CONTRACT_ADDRESS = process.env.CHARITY_CONTRACT_ADDRESS;
const DEPLOYMENT_BLOCK = 12262864;
const CHUNK_SIZE = 9000;

const CACHE_DURATION = 60 * 1000;
const RPC_MAX_ATTEMPTS = 4;

type WithdrawalRecord = {
  action: "Transfer" | "Full Transfer";
  administratorWallet: string;
  recipientWallet: string;
  fundCategory: number | null;
  allocations: string[] | null;
  narration: string;
  amountWei: string;
  amountETH: string;
  timestamp: string;
  transferredAt: string;
  transactionHash: string;
  blockNumber: number;
  logIndex: number;
};

type HistoryData = {
  latestBlock: number;
  records: WithdrawalRecord[];
};

let cachedHistory: {
  expiresAt: number;
  data: HistoryData;
} | null = null;

let pendingHistory: Promise<HistoryData> | null = null;

async function withRpcRetry<T>(
  operation: () => Promise<T>
): Promise<T> {
  for (let attempt = 0; attempt < RPC_MAX_ATTEMPTS; attempt++) {
    try {
      return await operation();
    } catch (error) {
      const message =
        error instanceof Error
          ? error.message
          : String(error);

      const isRateLimit =
        /too many requests|-32005|429|rate limit/i.test(
          message
        );

      if (!isRateLimit || attempt === RPC_MAX_ATTEMPTS - 1) {
        throw error;
      }

      const waitTime = 1000 * 2 ** attempt;

      console.warn(
        `Sepolia RPC rate limit. Retrying in ${waitTime}ms.`
      );

      await new Promise((resolve) =>
        setTimeout(resolve, waitTime)
      );
    }
  }

  throw new Error("Sepolia RPC request failed");
}

async function loadWithdrawalHistory(): Promise<HistoryData> {
  if (!CONTRACT_ADDRESS) {
    throw new Error("Charity contract address is missing");
  }

  if (
    cachedHistory &&
    cachedHistory.expiresAt > Date.now()
  ) {
    return cachedHistory.data;
  }

  if (pendingHistory) {
    return pendingHistory;
  }

  pendingHistory = (async () => {
    const network = await withRpcRetry(
      () => provider.getNetwork()
    );

    if (Number(network.chainId) !== 11155111) {
      throw new Error("Connected to the wrong network");
    }

    const latestBlock = await withRpcRetry(
      () => provider.getBlockNumber()
    );

    const transferredEvent =
      charityContract.interface.getEvent(
        "CharityFundsTransferred"
      );

    const allFundsTransferredEvent =
      charityContract.interface.getEvent(
        "CharityAllFundsTransferred"
      );

    if (!transferredEvent || !allFundsTransferredEvent) {
      throw new Error("Outgoing transfer events not found");
    }

    const logs: Awaited<
      ReturnType<typeof provider.getLogs>
    > = [];

    for (
      let fromBlock = DEPLOYMENT_BLOCK;
      fromBlock <= latestBlock;
      fromBlock += CHUNK_SIZE
    ) {
      const toBlock = Math.min(
        fromBlock + CHUNK_SIZE - 1,
        latestBlock
      );

      const batchLogs = await withRpcRetry(() =>
        provider.getLogs({
          address: CONTRACT_ADDRESS,
          fromBlock,
          toBlock,
          topics: [[
            transferredEvent.topicHash,
            allFundsTransferredEvent.topicHash,
          ]],
        })
      );

      logs.push(...batchLogs);
    }

    const records: WithdrawalRecord[] = logs.map((log) => {
      const parsed = charityContract.interface.parseLog(log);

      if (!parsed) {
        throw new Error(
          "Unable to decode outgoing transfer event"
        );
      }

      const administratorWallet = String(parsed.args[0]);
      const recipientWallet = String(parsed.args[1]);

      let amountWei: bigint;
      let timestamp: bigint;
      let action: "Transfer" | "Full Transfer";
      let fundCategory: number | null = null;
      let allocations: string[] | null = null;
      let narration: string;

      if (parsed.name === "CharityFundsTransferred") {
        fundCategory = Number(parsed.args[2]);
        amountWei = BigInt(parsed.args[3]);
        narration = String(parsed.args[4]);
        timestamp = BigInt(parsed.args[5]);
        action = "Transfer";
      } else if (
        parsed.name === "CharityAllFundsTransferred"
      ) {
        amountWei = BigInt(parsed.args[2]);

        allocations = Array.from(
          parsed.args[3] as readonly bigint[],
          (allocation) => BigInt(allocation).toString()
        );

        narration = String(parsed.args[4]);
        timestamp = BigInt(parsed.args[5]);
        action = "Full Transfer";
      } else {
        throw new Error(
          "Unexpected outgoing transfer event"
        );
      }

      return {
        action,
        administratorWallet,
        recipientWallet,
        fundCategory,
        allocations,
        narration,
        amountWei: amountWei.toString(),
        amountETH: formatEther(amountWei),
        timestamp: timestamp.toString(),
        transferredAt: new Date(
          Number(timestamp) * 1000
        ).toISOString(),
        transactionHash: log.transactionHash,
        blockNumber: log.blockNumber,
        logIndex: log.index,
      };
    });

    // Save transfer records in Neon without creating duplicates.
    for (const record of records) {
      await prisma.withdrawal.upsert({
        where: {
          transactionHash: record.transactionHash,
        },
        update: {
          administrator: record.administratorWallet,
          recipient: record.recipientWallet,
          amount: record.amountETH,
          narration: record.narration,
          blockNumber: BigInt(record.blockNumber),
        },
        create: {
          administrator: record.administratorWallet,
          recipient: record.recipientWallet,
          amount: record.amountETH,
          narration: record.narration,
          transactionHash: record.transactionHash,
          blockNumber: BigInt(record.blockNumber),
          createdAt: new Date(record.transferredAt),
        },
      });
    }

    records.sort(
      (a, b) =>
        b.blockNumber - a.blockNumber ||
        b.logIndex - a.logIndex
    );

    const data = {
      latestBlock,
      records,
    };

    cachedHistory = {
      expiresAt: Date.now() + CACHE_DURATION,
      data,
    };

    return data;
  })();

  try {
    return await pendingHistory;
  } finally {
    pendingHistory = null;
  }
}

export async function getWithdrawalHistory(
  page = 1,
  limit = 10
) {
  if (!Number.isInteger(page) || page < 1) {
    throw new Error("Invalid page number");
  }

  if (!Number.isInteger(limit) || limit < 1 || limit > 100) {
    throw new Error("Limit must be between 1 and 100");
  }

  const { latestBlock, records } =
    await loadWithdrawalHistory();

  const startIndex = (page - 1) * limit;

  return {
    network: "Sepolia",
    chainId: 11155111,
    latestBlock,
    total: records.length,
    page,
    limit,
    totalPages: Math.ceil(records.length / limit),
    withdrawals: records.slice(
      startIndex,
      startIndex + limit
    ),
  };
}
