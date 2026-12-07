# Deployment

onetech.info is a static site hosted on [Cloudflare Workers](https://developers.cloudflare.com/workers/static-assets/) using the free plan. A GitHub Actions workflow rebuilds and deploys it whenever the game data changes.

## How it works

[`.github/workflows/deploy.yml`](.github/workflows/deploy.yml) runs every hour, on pushes to `master`, and on demand from the Actions tab. Each run:

1. Looks up the latest commit of [OneLifeData7](https://github.com/jasonrohrer/OneLifeData7). If that commit and this repo's commit were already deployed, it stops here.
2. Runs `node process download` and `npm run build` inside a `node:10-buster` Docker container. The processing script depends on `canvas@1`, and the site on `node-sass@4` and `webpack@3`, none of which build on modern Node.
3. Runs [`deploy/stage.sh`](deploy/stage.sh), which copies `public/` into two directories, one per site.
4. Deploys each directory to its own Worker with the [`cf` CLI](https://developers.cloudflare.com/cf/):

| Worker | Domains | Data |
|---|---|---|
| `onetech` | onetech.info, www.onetech.info | `static/` (latest released game version) |
| `onetech-edge` | edge.onetech.info | `static-edge/` (latest game data on master) |

Each site is split out because the free plan allows 20,000 files per Worker, and each site is about 13,000 files on its own. `pretty-json` is left out since the site never loads it.

The Worker config is in [`deploy/cloudflare.config.ts`](deploy/cloudflare.config.ts). Paths that don't match a file fall back to `index.html`, so links to item pages work with the Vue router's history mode.

Cloudflare only uploads files whose contents changed, so a game update uploads just the affected objects and sprites.

## Setting it up yourself

1. Create a free [Cloudflare](https://dash.cloudflare.com) account and register a workers.dev subdomain under **Workers & Pages**.
2. Create an API token from the **Edit Cloudflare Workers** template.
3. Add two repository secrets on GitHub: `CLOUDFLARE_API_TOKEN` (the token) and `CLOUDFLARE_ACCOUNT_ID` (shown on the Cloudflare dashboard).
4. Run the **Deploy** workflow from the Actions tab. When it finishes, both sites are live at `onetech.<subdomain>.workers.dev` and `onetech-edge.<subdomain>.workers.dev`.
5. To use your own domain, add it to Cloudflare, point your registrar's nameservers at Cloudflare, and once the zone is active, add each hostname as a custom domain on its Worker under **Settings → Domains & Routes**.

The site uses the edge data when the first part of the hostname ends in `edge`, such as `edge.onetech.info` or `onetech-edge.<subdomain>.workers.dev`.

GitHub disables scheduled workflows in public repositories after 60 days without commits. To prevent that, the workflow re-enables itself on the first of each month. If it is ever disabled anyway, re-enable it from the Actions tab.

## Alternatives

To host the site on your own server instead, see [SERVER.md](SERVER.md). To build it on your own machine, see the [README](README.md).
