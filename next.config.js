const nextConfig = {
  outputFileTracingIncludes: {
    '/*': ['./lib/generated/prisma/**/*'],
    '/api/**/*': ['./lib/generated/prisma/**/*'],
  },

  webpack: (config) => {
    config.watchOptions = {
      ...config.watchOptions,
      ignored: ['**/data/**'],
    };

    return config;
  },
};

module.exports = nextConfig;