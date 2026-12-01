# test

Working copy of the Zero to Hero Survival Compendium: an offline-first PWA of HTML survival guides, interactive tools and JSON data, plus the plans and audits from its February 2026 upgrade work. Last commits are from 2026-02; treat it as maintenance until the owner says otherwise. The [README](README.md) still describes a generic Express test server, not the compendium; read [CHANGELOG.md](CHANGELOG.md) for what the app contains.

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
- Regenerate the service-worker cache list and validate data: `bash build.sh`
- Rebuild the search index: `node scripts/build-search-index.js`

## Rules
- `package.json` only defines `start`, `dev`, `audit` and `test`. The `Makefile` targets and `.github/workflows/ci.yml` / `deploy.yml` call `npm run build`, `build:css`, `build:validate`, `check-sizes` and `build:cache`, which do not exist here, so CI and most `make` targets fail until that is fixed.
- `bash build.sh` rewrites `sw.js` in place and bumps its cache version; run it after adding, removing or renaming guides, tools or data files.
- Adding a guide category touches several files that must stay in sync; follow `.skills/new-topic/new-topic/SKILL.md`.
- Don't hand-edit `js/dist/` or `css/main.min.css`; regenerate them from `js/` and `css/main.css`.
- `make clean` deletes every `*.min.css` and `*.min.js`, including the tracked `css/main.min.css`.
- Work on a branch; never commit to `main` directly.

## Memory
- Durable context index: [docs/memory/README.md](docs/memory/README.md)
- Plans: `ZTH_*_Plan.md` and `upgrade-batch-*.md` at the root · Changes: [CHANGELOG.md](CHANGELOG.md)
- At handoff, record branch, commit, checks run and the first next action in the PR description.
