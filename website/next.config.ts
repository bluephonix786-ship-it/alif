import type { NextConfig } from "next";
const config: NextConfig = {
  output: "export", trailingSlash: true, images: { unoptimized: true },
  transpilePackages: ["react-native-web"],
  turbopack: { root: __dirname, resolveAlias: { "react-native": "react-native-web" } },
};
export default config;
