# source-data —— 构建与改名原始数据源

> 中文版：[README.md](README.md) | English version: [README_en.md](README_en.md)

本目录保留把 Z 系母体 H.265 代码整理成本仓库时实际使用的输入文件，方便审计与复现。它是**构建记录**，因此文件内部保留了当时的绝对路径；仓库正文（根 README、`llms.txt`、`dep\README*`）不写绝对路径。

## 文件清单

- **`codebuilder\Z-H265.code_cfg`** — CodeBuilder（SourceCodeBuilderTool）导出配置：5 条规则把母体 H.265 目录导出到 `src\`（排除 `Z.DrawEngine.H265.pas` 显示桥），把 Z 系基础、光栅库闭包及 3 个共享 `Z.h264.*` 辅助单元导出到 `dep\`（`<core-lib>\Render` 216 项、`<core-lib>` 86 项、`<core-lib>\h264` 3 项），把 Lazarus 实验台导出到 `demo\`，并清洗 `Z.Define.inc`
- **`pascal-unit-rewriter\job.json`** — PascalRewriteModelCli 的 `pascal-unit-rewrite/v1` 任务单：19 条 Unit 规则，把 `src\` 的 `Z.h265.*`（16 个 `.pas` + 3 个 `.inc`：`CabacDec.Data.inc`、`Tables.Data.inc`、`Tables.Idct.inc`）改名为 `H265.*`，0 条 Symbol / 0 条 Custom
- **`pascal-unit-rewriter\Z-H265.OX2`** — 由任务单生成的工作区（五流：Define / Unit / Pattern / Custom / Cfg），可用 PRP 的 GUI 建模器打开查看
- **`pascal-unit-rewriter\Z-H265_Model.OX2`** — 由任务单生成的 PRP 执行模型（三流：Unit / Pattern / Custom），供 `PRP.exe -M:<model> -D:<目录>` 使用

## 原始绝对路径与重跑前提

- `Z-H265.code_cfg` 的源目录指向母体 `<core-lib>\h265`、`<core-lib>\Render`、`<core-lib>`、`<core-lib>\h264` 与 `<demos>\h265_demo`，目标目录指向 `<repos>\Z-H265`；`job.json` 的 `source_dir` 指向 `<repos>\Z-H265`，`workspace_output` / `model_output` 指向 `<temp>\zh265_scb\rewrite\`，`units[].source` 指向改名前的 `<repos>\Z-H265\src\Z.h265.*`，PRP 输出目录为 `<repos>\Z-H265`。
- 这些路径是当时构建机（TestHost-1）的盘符映射：`<core-lib>` 为 Z 系核心库共享盘，`<repos>` 为 Git 仓库共享盘，`<demos>` 为 Lazarus/FPC 演示盘；换机器重跑前请按实际挂载点调整。
- **不能对当前源码树原样重跑**：现有 `src\` 的单元已经是 `H265.*`，`Z.h265.*` 文件已不存在，直接执行 `job.json` 的 PRP 步骤会因找不到源文件失败或无效。正确复现顺序是：
  1. 在干净目录用 `codebuilder\Z-H265.code_cfg` 重新导出（包含递归补齐的 `Z.MemoryRaster.WEBP.VP8Tables.inc`、`Z.MemoryRaster.Font.Data.inc`、`Z.MemoryRaster.MorphologySegmentation.BuildGeometryV1/V2.inc` 4 个二级 include；`src\H265.Writer.pas` 等单元无需改动母体 include 指令）；
  2. 用 `pascal-unit-rewriter\job.json` 重新生成/确认 `_Model.OX2`，对新导出树运行 `PRP.exe -M:<model> -D:<新仓库>`（PRP 成功也可能返回退出码 1，以日志 `done.` 与产物为准；运行后应核对 `dep\` 未被误改，并清理注释/MemoDocs/`.s` 中残留的 `Z.h265.*` 写法）；
  3. 在仓库 `demo\pmmake.pms` 的 `--build --mode=Release` 上做改名后的全量编译复验。
- 工具版本：CodeBuilder 为 SourceCodeBuilderTool（headless CLI），PascalRewriteModelCli / PRP 为 2026-12-20 的构建版本，pmmake 为 Z-PasMake；源数据文件保持当时的原始字节，未做改写。

## 说明

- `Z-H265.code_cfg`、`job.json` 中的绝对路径仅用于记录本次构建来源，不代表仓库使用这些路径。
- 本目录的配置文件与模型随仓库按 GPL-3.0-or-later 分发；其中 `job.json` 的 `source_dir` 与路径字段是历史记录，不需要也不建议在普通使用者机器上执行。