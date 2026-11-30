import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  /* config options here */
  // Geliştirme sunucusu, 127.0.0.1 üzerinden açılan sayfaların HMR isteğini
  // varsayılan olarak engeller; engellenince sayfa etkileşimli çalışmaz.
  allowedDevOrigins: ["127.0.0.1"],
  cacheComponents: true,
  partialPrefetching: true,
  turbopack: {
    rules: {
      "*.css": {
        loaders: ["@tailwindcss/turbopack"],
        as: "*.css",
      },
    },
  },
};

export default nextConfig;
