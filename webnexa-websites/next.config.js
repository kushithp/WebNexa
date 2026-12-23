/** @type {import('next').NextConfig} */
const nextConfig = {
  reactStrictMode: true,
  // Enable data fetching for dynamic routes
  trailingSlash: true,
  // Images configuration for Supabase storage
  images: {
    domains: ['localhost', 'supabase.co', 'storage.googleapis.com'],
  },
  // TypeScript strict mode
  typescript: {
    // !! WARN !!
    // Dangerously allow production builds to successfully complete even if
    // your project has type errors.
    // !! WARN !!
    ignoreBuildErrors: true,
  },
  // webpack config for larger projects
  webpack: (config) => {
    config.resolve.alias = {
      ...config.resolve.alias,
      '@': config.resolve.alias['@'] || './src',
    };
    return config;
  },
}

module.exports = nextConfig