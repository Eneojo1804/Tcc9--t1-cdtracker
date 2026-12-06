
const nextConfig = {
  outputFileTracingIncludes: {
    "/api/donations/verify": [
      "./lib/generated/prisma/**/*",
    ],
    "/api/donations/history": [
      "./lib/generated/prisma/**/*",
    ],
    "/api/charity/withdrawals": [
      "./lib/generated/prisma/**/*",
    ],
  },

  webpack: (config) => {
    config.watchOptions = {
      ...config.watchOptions,
      ignored: ["**/data/**"],
    };

    return config;
  },
};

module.exports = nextConfig;
