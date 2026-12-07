import { defineConfig } from "cf/config";

const edge = process.env.ONETECH_SITE === "edge";

export default defineConfig({
  worker: {
    name: edge ? "onetech-edge" : "onetech",
    compatibilityDate: "2026-09-21",
    assets: { notFoundHandling: "single-page-application" },
  },
});
