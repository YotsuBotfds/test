# Durable context index

Existing docs stay where they are. Read the one whose trigger matches your task.

## Plans and audits (root)
- [ZTH_Full_Webapp_Audit.md](../../ZTH_Full_Webapp_Audit.md) — read when you need the 2026-02 audit of the whole app.
- [ZTH_Audit_Implementation_Plan.md](../../ZTH_Audit_Implementation_Plan.md) — read when fixing findings from that audit.
- [ZTH_Implementation_Plan.md](../../ZTH_Implementation_Plan.md) — read when adding or expanding guides for content gaps.
- [ZTH_Content_Upgrade_MultiAgent_Plan.md](../../ZTH_Content_Upgrade_MultiAgent_Plan.md) and `upgrade-batch-1.md` … `upgrade-batch-6.md` — read when upgrading guide content in batches.
- [ZTH_UX_Deep_Dive_2026.md](../../ZTH_UX_Deep_Dive_2026.md), [ZTH_UX_Upgrade_MultiAgent_Plan.md](../../ZTH_UX_Upgrade_MultiAgent_Plan.md) — read when changing UX.
- [ZTH_Webapp_Upgrade_MultiAgent_Plan.md](../../ZTH_Webapp_Upgrade_MultiAgent_Plan.md) — read when working on infrastructure.
- [ZTH_Rebuild_From_Scratch_Plan.md](../../ZTH_Rebuild_From_Scratch_Plan.md) — read when you need a full description of what the app is.

## Reference (`docs/`)
- [docs/BUILD_SCRIPT_README.md](../BUILD_SCRIPT_README.md) — read before running or changing `build.sh`.
- [docs/GUIDE_TEMPLATE.md](../GUIDE_TEMPLATE.md) — read when writing or restructuring a guide.
- [docs/IMPROVEMENT_PLAN.txt](../IMPROVEMENT_PLAN.txt), [docs/IMPROVEMENT_PLAN_EXECUTION_ORDER.txt](../IMPROVEMENT_PLAN_EXECUTION_ORDER.txt) — read for the earlier improvement plan.
- `docs/archive/` — historical summaries of finished features; read only when tracing why a feature exists.

## Gotchas
- `package.json` lacks the `build*` and `check-sizes` scripts that `Makefile` and `.github/workflows/ci.yml` call (evidence: `package.json`, `ci.yml`). verified 2026-12-01
- `README.md` describes an Express test server, not the compendium (evidence: `README.md`, `CHANGELOG.md`). verified 2026-12-01
