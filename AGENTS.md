# test

Working copy of the Zero to Hero Survival Compendium: an offline-first PWA of HTML survival guides, interactive tools and JSON data, plus the plans and audits from its February 2026 upgrade work. Treat this repository as maintenance. The [README](README.md) distinguishes the root site from the Express test server. See [CHANGELOG.md](CHANGELOG.md) for site history.

## Layout
- `index.html`, `sw.js`, `manifest.json` — app shell, service worker, PWA manifest
- `js/` — app modules; `js/dist/` is minified output written by `scripts/minify-js.js`
- `css/main.css` — styles; `css/main.min.css` is minified output of `scripts/minify-css.js`
- `guides/` — one HTML file per guide; `guides/archived/` holds retired guides
- `server.js`, `public/` — Express dev server serving `public/` on port 3000

## Commands
Run from the repo root (dependencies come from `package.json`):
- Test: `npm test`
- Dev server: `npm start`
- Validate data and the core shell, then bump the cache version: `bash build.sh`
- Rebuild the search index: `node scripts/build-search-index.js`

## Rules
- Use Node 24 and `npm ci` before running the build and validation scripts. Run `npm run build:validate` and `npm run check-sizes` separately for the full result.
- `bash build.sh` validates the existing `CORE_CACHE_URLS` list and bumps `CACHE_VERSION` in `sw.js` on success. Edit the list explicitly if the core shell changes and run it after adding, removing or renaming guides, tools or data files.
- Adding a guide category touches several files that must stay in sync; follow `.skills/new-topic/new-topic/SKILL.md`.
- Don't hand-edit `js/dist/` or `css/main.min.css`; regenerate them from `js/` and `css/main.css`.
- `make clean` deletes every `*.min.css` and `*.min.js`, including the tracked `css/main.min.css`.
- Work on a branch; never commit to `main` directly.

## Memory
- Durable context index: [docs/memory/README.md](docs/memory/README.md)
- Plans: `ZTH_*_Plan.md` and `upgrade-batch-*.md` at the root · Changes: [CHANGELOG.md](CHANGELOG.md)
- At handoff, record branch, commit, checks run and the first next action in the PR description.
