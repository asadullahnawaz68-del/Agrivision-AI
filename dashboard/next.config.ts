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
      {
        // Without this the browser asks for every picture again on each visit. After a change to
        // one of these files, give it a new name, because browsers keep the old one for a week.
        source: "/site/:path*",
        headers: [{ key: "Cache-Control", value: "public, max-age=604800" }],
      },
    ];
  },
};

export default config;
