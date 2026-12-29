import type { NextConfig } from "next";

const config: NextConfig = {
  poweredByHeader: false,
  // Set in the Dockerfile: builds a small server with only the packages that it needs.
  output: process.env.BUILD_STANDALONE ? "standalone" : undefined,
  async headers() {
    return [
      {
        source: "/:path*",
        headers: [
          { key: "X-Frame-Options", value: "DENY" },
          { key: "X-Content-Type-Options", value: "nosniff" },
          { key: "Referrer-Policy", value: "strict-origin-when-cross-origin" },
        ],
      },
    ];
  },
};

export default config;
