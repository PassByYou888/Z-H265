# source-data — raw build and rename inputs

> Chinese version: [README.md](README.md) | English version: [README_en.md](README_en.md)

This directory keeps the exact input files used to assemble this repository from the Z-framework H.265 mother tree, for audit and reproducibility. It is a **build record**, so its files retain the original absolute paths used at build time; the repository body (root README, `llms.txt`, `dep\README*`) contains no absolute drive paths.

## Contents

- **`codebuilder\Z-H265.code_cfg`** — CodeBuilder (SourceCodeBuilderTool) export config: 5 rules export the mother H.265 directory into `src\` (excluding the `Z.DrawEngine.H265.pas` display bridge), the Z-framework base, raster-library closure, and 3 shared `Z.h264.*` helper units into `dep\` (`<core-lib>\Render` 216 items, `<core-lib>` 86 items, `<core-lib>\h264` 3 items), the Lazarus labs into `demo\`, and clean `Z.Define.inc`
- **`pascal-unit-rewriter\job.json`** — PascalRewriteModelCli `pascal-unit-rewrite/v1` job spec: 19 Unit rules renaming `Z.h265.*` in `src\` (16 `.pas` + 3 `.inc`: `CabacDec.Data.inc`, `Tables.Data.inc`, `Tables.Idct.inc`) to `H265.*`; 0 Symbol rules, 0 Custom rules
- **`pascal-unit-rewriter\Z-H265.OX2`** — Workspace generated from the job spec (five streams: Define / Unit / Pattern / Custom / Cfg), viewable in the PRP GUI modeler
- **`pascal-unit-rewriter\Z-H265_Model.OX2`** — PRP execution model generated from the job spec (three streams: Unit / Pattern / Custom) for `PRP.exe -M:<model> -D:<directory>`

## Original absolute paths and rerun preconditions

- `Z-H265.code_cfg` points at mother sources `<core-lib>\h265`, `<core-lib>\Render`, `<core-lib>`, `<core-lib>\h264`, and `<demos>\h265_demo`, with destination `<repos>\Z-H265`; `job.json` sets `source_dir` to `<repos>\Z-H265`, `workspace_output` / `model_output` to `<temp>\zh265_scb\rewrite\`, `units[].source` to the pre-rename `<repos>\Z-H265\src\Z.h265.*`, and PRP output to `<repos>\Z-H265`.
- These are drive mappings of the build machine (TestHost-1): `<core-lib>` is the shared Z core library drive, `<repos>` the shared Git repository drive, `<demos>` the Lazarus/FPC demo drive. Adjust to your mounts before rerunning elsewhere.
- **Do not rerun these files against the current tree as-is**: `src\` now contains `H265.*` files and `Z.h265.*` no longer exists, so running the PRP step from `job.json` directly would fail or do nothing. The correct reproduction order is:
  1. Export into a clean directory with `codebuilder\Z-H265.code_cfg` (the config includes the 4 second-level includes `Z.MemoryRaster.WEBP.VP8Tables.inc`, `Z.MemoryRaster.Font.Data.inc`, and `Z.MemoryRaster.MorphologySegmentation.BuildGeometryV1/V2.inc`; no mother-tree include edits are needed for `src\H265.Writer.pas` and siblings);
  2. Regenerate or reuse the `_Model.OX2` from `pascal-unit-rewriter\job.json` and run `PRP.exe -M:<model> -D:<new repo>` on the fresh export (PRP may return exit code 1 even on success; judge by the `done.` log and outputs; afterwards confirm `dep\` has no unintended edits and clean any remaining `Z.h265.*` mentions in comments/MemoDocs/`.s`);
  3. Rebuild the repository with `pmmake demo\pmmake.pms --build --mode=Release` as the post-rename compile gate.
- Tool versions: CodeBuilder is SourceCodeBuilderTool (headless CLI), PascalRewriteModelCli / PRP are the 2026-12-20 builds, pmmake is Z-PasMake; files here keep their original bytes.

## Notes

- Absolute paths in `Z-H265.code_cfg` and `job.json` record where the build ran; they are not runtime requirements of the repository.
- These configs and models are distributed with the repository under GPL-3.0-or-later; the `source_dir` and path fields in `job.json` are historical and need not (and should not) be executed on an end-user machine.