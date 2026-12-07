import { defineWranglerConfig } from "wrangler/experimental-config";

export default defineWranglerConfig({
  assetsDirectory: process.env.ONETECH_SITE === "edge" ? "out/edge" : "out/main",
});
