# Z-H265 平台、编译器与兼容性统一规范

> 适用项目：`Z-H265`（GitHub：`PassByYou888/Z-H265`）
> 规范版本：Z 系 GitHub 开源项目《平台与编译器兼容性统一规范》v1.0（2026-12-21）
> 整理基线：`main` 分支提交 `e25a699`（整理前 HEAD）；证据来自仓库 README、`docs/`、`THIRD_PARTY_NOTICES.md` 与本次文件扫描。

## 1. 规范摘要

- 项目定位：Object Pascal H.265/HEVC IRAP 编解码库（Annex-B 门面 + 16x16 CTB 帧内编解码 + Win64 SIMD）
- 实现语言：Object Pascal + Win64 x64 汇编/对象文件（FPC/Lazarus 与 Delphi）
- 已验证平台与编译器：见第 3 节（只列仓库有记录者）。
- 源码设计或可移植目标：1 条，见第 4 节。
- 明确不支持或未实测：2 条，见第 4 节。
- 统一结论：Windows x64 上 FPC 3.2.2 3/3 编译与三台自测通过；Linux x86_64 上 FPC 3.2.2 编译通过并完成控制台编码→解码回环冒烟（LCL demo 未在 Linux 构建）；Delphi 快照未复测；其他平台未验证。

## 2. 兼容性分级图例

- L1 运行级验证：已在目标 OS/CPU 上编译并实际运行测试、演示或自测通过。
- L2 编译级验证：已在目标 OS/CPU 上编译链接通过，但未运行或仅少量运行。
- L3 源码可用、未记录实测：源码或构建脚本面向该目标，但仓库内没有可核实的构建/运行记录；对外不宣称已支持。
- L4 明确不支持/不适用：编译期拒绝、文档明确不支持或不在项目职责范围。

## 3. 已验证环境

- FPC 3.2.2（Windows x64，Lazarus Release）：CodeBuilder 导出后 `pmmake` 基线编译 3/3 通过，PRP 改名后再次编译 3/3 通过；三台 `-auto` 自测 55 / 153 / 25 全部 PASS、0 FAIL、exit 0；`pmmake` 幂等。
- Delphi 13 语法兼容；本次导出的仓库快照未用 Delphi 13 `dcc64` 单独复测。
- FPC 3.2.2（Linux x86_64，Ubuntu 22.04.5 LTS，`fpc -Mdelphi -O1` 直接编译 `src` + `dep`，控制台冒烟程序在 `tests/linux_smoke/`，2026-12-24）：单元全量编译通过；128×128 4 帧（每帧 IDR，QP 26）编码→解码回环在单 slice / 固定 4 slice / 自动线程三种模式下全部通过（平均亮度误差 1.25 / 1.22 / 1.24 LSB，exit 0）。LCL GUI demo 未在 Linux 构建；Win64 `.obj`/汇编 SIMD 在 Linux 不参与编译，走纯 Pascal 路径。

## 4. 源码设计目标、未验证平台与不支持项

源码设计或可移植目标：

- 非 Win64 / ARM / 移动端走纯 Pascal 路径，但未实测。

未验证或明确不支持：

- macOS、ARM、移动端：未实测。
- Linux x86_64：库单元与控制台冒烟为 L1 运行级验证；LCL GUI demo 未在 Linux 构建。
- 完整 HEVC 通用解码（High profile、B 帧、10-bit 等）不在本库范围；仅 8-bit 4:2:0 intra-IRAP 子集。

## 5. 编译器、语言模式与构建链

- FPC 3.2.2（Windows x64 / Linux x86_64）与 Delphi 13 语法兼容；Delphi 快照未复测。
- `dep/` 包含 Z 底座闭包；Win64 使用 `.obj`/汇编 SIMD 路径。

## 6. 运行时与外部依赖

- 无外部 FFmpeg 或编解码 DLL；纯 Pascal + 随仓 Win64 汇编对象。
- 不包含 x265。

## 7. 兼容性边界与已知限制

- 只实现 HEVC 8-bit 4:2:0 intra-IRAP 子集；不适合通用播放器。
- Windows x64（库 + 三台 LCL demo）与 Linux x86_64（库 + 控制台冒烟）已验证；macOS/ARM/移动端未验证。

## 8. 构建与验证入口

- 在仓库根用 `pmmake demos\pmmake.pms` 生成工程；Lazarus 4.8 或 Delphi 打开工程，或用 pmmake 整树构建。
- 把 `src` 与 `dep` 加入搜索路径使用库单元。

## 9. 复核记录与维护规则

- 本文件整理日期：2026-12-21；整理前基线提交：`e25a699`。
- 本次整理只新增说明文档，不改动源码、工程文件或构建脚本，不把 L2/L3 结论升级为运行级验证。
- 若在目标平台完成真实运行验证，请补充：OS 与版本、CPU 架构、编译器与版本、构建命令、运行或自测结果、日期，再把相应目标从 L2/L3 上调。
- 2026-12-24：Linux x86_64 从 L3 上调为 L1（仅库单元与 `tests/linux_smoke/` 控制台冒烟）——`QPCFreq`/`NowTicks`/`QPCNow` 改用 `clock_gettime(CLOCK_MONOTONIC)` 纳秒（`FDbgFreq = 1e9`），CPU 拓扑与物理核数在 Linux 读 `/proc/cpuinfo`，`uses` 中 Windows 单元改为条件引用。
- 新增目标平台、编译器版本或条件编译分支时，须同步更新本文件与 README；若只记录理论可移植性，必须明确标注 L3 而非“已支持”。
