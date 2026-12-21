# Z-H265 许可协议统一说明

> 适用项目：`Z-H265`（GitHub：`PassByYou888/Z-H265`）
> 规范版本：Z 系 GitHub 开源项目《许可协议统一规范》v1.0（2026-12-21）
> 整理基线：`main` 分支提交 `e25a699`（整理前 HEAD）；本文件只汇总许可事实，不替代根 `LICENSE` 与第三方许可原文，也不构成法律意见。

## 1. 结论速览

- 项目定位：Object Pascal H.265/HEVC IRAP 编解码库（Annex-B 门面 + 16x16 CTB 帧内编解码 + Win64 SIMD）
- 根许可：**GPL-3.0-or-later**
- SPDX 标识：`GPL-3.0-or-later`
- 版权归属：Copyright (C) 2026 老张（PassByYou888）；FFmpeg 派生部分版权归 FFmpeg 贡献者
- 根许可全文：`LICENSE`（完整 GPLv3 全文）
- 第三方材料登记：`THIRD_PARTY_NOTICES.md` 逐项清单 + `LICENSES/` 许可全文
- 许可结构：GPL-3.0-or-later 主许可 + FFmpeg LGPL-2.1-or-later 派生部分与第三方组件原许可（已登记）
- 商业分发关注度：**中**。第三方与 FFmpeg 派生已登记并附全文，AES/Int128 已洁净替换；仍需处理 HEVC 专利池与 LGPL/GPL 双层合规。

## 2. 原创部分与许可范围

本仓库的原创编解码代码、demo 与文档由老张编写，按 GPL-3.0-or-later 发布；`src/` 中有部分 FFmpeg HEVC 表与参考实现派生，`dep/` 为 Z 底座闭包。

## 3. 第三方组件与派生来源

- FFmpeg HEVC 派生：`src/H265.CabacDec.Data.inc` 的 CABAC 表逐字取自 FFmpeg 生成表；`H265.Deblock.pas`、`Transform.pas`、`IntraPred.pas`、`Encoder.pas`、`Decoder.pas`、`Residual.pas`、`Params.pas`、`Tables.pas`、`CABAC.pas` 等参照 FFmpeg 的 HEVC 实现编写；上游版权含 Guillaume Martres、Gildas Cocherel 及 FFmpeg 贡献者，许可 LGPL-2.1-or-later（本仓库未使用可选 GPL 模块）。
- 图形与图像闭包：AGG 2.4 / AggPasMod（AGG 2.4 Public License）、pascal_jls（MIT）、CharLS 参考（BSD-3-Clause）、IJG JPEG（IJG License）、libwebp 派生（BSD-3-Clause，Google）。
- 基础组件：JsonDataObjects（MIT）、mbed TLS Blowfish（Apache-2.0）、MD5 汇编（MPL-2.0 或 LGPL-3.0-or-later，按 LGPL-3.0-or-later 使用）。
- `dep/Z.AES.pas` 与 `dep/Z.Int128.pas` 已替换为独立编写的洁净实现；未包含 x265 源代码。
- 完整逐项见 `THIRD_PARTY_NOTICES.md` 与 `LICENSES/`（含 LGPL-2.1、LGPL-3.0、Apache-2.0、BSD-3-Clause、MIT、IJG、AGG-2.4 等）。

## 4. 非代码资产、预编译产物与外部依赖

- 演示测试码流与截图；不随仓第三方二进制库。
- Win64 COFF `.obj` 与汇编源码随仓提供；FFmpeg 派生表属于上游 LGPL 内容。

## 5. 专利、标准与名称

- H.265/HEVC 涉及独立专利池（Access Advance、Via LA 等）；GPL 只涉及版权，不授予专利许可。
- 商业分发 HEVC 编解码器前需自行做专利许可评估。

## 6. 分发义务与使用前自评

- 分发源码或二进制前：保留 `LICENSE`、版权声明与源文件头归属；随分发附带仓库现有 `THIRD_PARTY_NOTICES.md` 与 `LICENSES/` 中的第三方声明与全文。如项目为 GPL 许可，须按 GPLv3 提供对应源码并沿用同一许可。
- 修改第三方文件时：保留原版权头与许可声明，并注明修改内容与日期。
- 商业分发、闭源集成、应用商店或硬件内置前：逐项核对第 3、4、5 节的第三方条款与专利状态；GPL 项目不得把衍生作品改为闭源专有许可。
- 不接受任一残余风险时：先替换相关组件或取得授权，否则不要使用或分发。

## 7. 残余风险与待办

- FFmpeg 派生部分须同时遵守 LGPL-2.1-or-later 与 GPL-3.0-or-later：保留 FFmpeg 版权与许可文本，注明修改。
- 本次导出的仓库快照未用 Delphi 13 `dcc64` 单独复测；非 Win64 / ARM / 移动端未实测。
- HEVC 专利许可风险由采用者承担。

## 8. 维护规则

- 根 `LICENSE` 是根许可的唯一权威文本；本文件只做汇总，冲突时以根许可与第三方原文为准。
- 新增或升级第三方代码、资源、预编译产物时，同步更新 `THIRD_PARTY_NOTICES.md`、`LICENSES/`、源文件头与本文件。
- 第三方许可不得被根许可覆盖或重写；不得删除上游版权头与许可文本。
- 修改本文件须更新整理日期与基线提交。

## 9. 声明

本文件不构成法律意见，不提供专利 FTO 分析，也不构成权利无瑕疵担保。采用前请按自身使用场景核对全部许可原文；有商业或合规疑问时咨询专业律师。
