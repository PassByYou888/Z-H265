# THIRD_PARTY_NOTICES — 第三方来源、版权与许可说明

本文档记录 `Z-H265` 仓库（GitHub: `PassByYou888/Z-H265`）中不属于作者
（老张 / PassByYou888）完全原创的代码、表格、算法移植与资源，以及它们各自的版权和许可。
**本文档与 `LICENSES/` 一起构成仓库的第三方许可合规材料；不是法律意见。**

## 0. 总体结论

- 本仓库以 **GPL-3.0-or-later** 分发；根目录 [`LICENSE`](LICENSE) 是完整 GPLv3 全文。
- 下列第三方组件中，能够核实的许可（LGPL-2.1-or-later、LGPL-3.0-or-later、MIT、BSD-3-Clause、
  Apache-2.0、IJG、AGG 2.4 Public License）均与 GPL-3.0-or-later 兼容；许可全文已放在
  [`LICENSES/`](LICENSES/)。
- **没有包含 x265 源代码**。`src/` 中关于 x265 的文字只用于描述码流互操作性与测试对比结果；
  x265 本身是 GPLv2 + 商业双许可项目，本仓库没有复制它的代码。今后不得把 x265 源码粘贴进本仓库，
  除非单独完成 GPLv2-only 与 GPLv3 的兼容性评估。
- 在本次合规整改中，`dep/Z.AES.pas` 与 `dep/Z.Int128.pas` 已替换为独立编写的清洁实现
  （FIPS-197 AES 与 128 位整数运算），不再包含原先来源未留档的第三方实现。
- H.265/HEVC 标准涉及独立专利池（Access Advance、Via LA 等），**GPL 只涉及版权，不授予专利许可**；
  商业分发 HEVC 编解码器前需自行做专利许可评估（详见 README 的 “Patent” 说明）。

## 1. 逐项归属与许可

### 1.1 FFmpeg HEVC 表与参考实现派生部分

- **文件**:
  - `src/H265.CabacDec.Data.inc`：CABAC 正常化/范围表逐字取自 FFmpeg 生成的 `hevc_cabac` 表。
  - `src/H265.Deblock.pas`、`src/H265.Transform.pas`、`src/H265.IntraPred.pas`、
    `src/H265.Encoder.pas`、`src/H265.Decoder.pas`、`src/H265.Residual.pas`、
    `src/H265.Params.pas`、`src/H265.Tables.pas`、`src/H265.CABAC.pas`：滤波、变换、预测、
    残差扫描、解析/编码顺序或上下文偏移参照 FFmpeg 的 HEVC 实现编写。
- **上游版权**: FFmpeg `libavcodec/hevc_cabac.c` 文件头声明
  `Copyright (c) 2012-2013 Guillaume Martres`、`Copyright (c) 2012-2013 Gildas Cocherel`，
  FFmpeg 项目及其贡献者保留其他版权。
- **上游许可**: LGPL-2.1-or-later（FFmpeg 主体；部分可选模块为 GPL，本仓库未使用可选 GPL 模块）。
- **许可全文**: [`LICENSES/LGPL-2.1.txt`](LICENSES/LGPL-2.1.txt)。
- **兼容性**: LGPL-2.1-or-later 允许按 GPLv2-or-later/GPLv3 组合分发；本仓库整体按 GPL-3.0-or-later 发布，
  并保留 FFmpeg 版权与许可提示。
- **修改声明**: Z-H265 在 2026 年对上述部分进行了 Pascal 化、HEVC 8-bit 4:2:0 intra-IRAP 子集裁剪、
  接口与命名重写及 Z 框架适配；修改后的文件仍受 LGPL-2.1-or-later 与 GPL-3.0-or-later 约束。

### 1.2 Z-H264 共享单元

- **文件**: `dep/Z.h264.Common.pas`、`dep/Z.h264.Stats.pas`、`dep/Z.h264.Types.pas`。
- **来源**: `Z-H264` 项目（<https://github.com/PassByYou888/Z-H264>），GPL-3.0-or-later；
  Z-H264 的历史来源包含 David Pethes（Fev）的 H.264 代码（GPLv3-or-later）及作者老张的 Z 框架适配。
- **许可**: GPL-3.0-or-later，与本文档根许可相同。
- **说明**: 保留原项目版权与许可；未在本仓库中重新声明为 MIT 或其他宽松许可。

### 1.3 Anti-Grain Geometry / AggPasMod（`Z.Agg.*`）

- **文件**: `dep/Z.Agg.*`（约 130 个 Pascal 单元/包含文件）。
- **版权**:
  - Anti-Grain Geometry 2.4：Copyright (C) 2002-2005 Maxim Shemanarev；
  - Pascal port：Copyright (c) 2005-2006 Milan Marusinec (AggPas)；
  - AggPasMod fork：Copyright (c) 2012-2017 Christian-W. Budde。
- **许可**: Anti-Grain Geometry Version 2.4 (Public License)：
  “Permission to copy, use, modify, sell and distribute this software is granted provided this
  copyright notice appears in all copies...”。
- **许可全文**: [`LICENSES/AGG-2.4.txt`](LICENSES/AGG-2.4.txt)。
- **说明**: 每个 `Z.Agg.*` 源文件头保留完整版权与许可简述；本仓库未修改该许可声明。

### 1.4 pascal_jls（`Z.JLS.*` 与 `Z.MemoryRaster.pas` JPEG-LS 部分）

- **文件**: `dep/Z.JLS.BaseCodec.pas`、`Z.JLS.BitIO.pas`、`Z.JLS.Codec.pas`、`Z.JLS.Decoder.pas`、
  `Z.JLS.Encoder.pas`、`Z.JLS.Global.pas`、`Z.JLS.Jpegmark.pas`、`Z.JLS.Lossless.pas`、
  `Z.JLS.Melcode.pas`；`dep/Z.MemoryRaster.pas` 中保留的 JPEG-LS 兼容路径。
- **上游**: <https://github.com/zekiguven/pascal_jls>，Copyright (c) 2018 zekiguven；
  其说明称基于 `<http://www.stat.columbia.edu/~jakulin/jpeg-ls/mirror.htm>` 的 JPEG-LS 实现。
- **许可**: MIT License（上游 `LICENSE` 已核对）。
- **许可全文**: [`LICENSES/MIT.txt`](LICENSES/MIT.txt)。

### 1.5 CharLS（JPEG-LS 缓存算术参考）

- **文件**: `dep/Z.JLS.BitIO.pas`（注释说明缓存算术按 CharLS `scan_decoder.hpp` 复制）、
  `dep/Z.JLS.Global.pas` / `Z.JLS.Lossless.pas`（CharLS 行为对照说明）。
- **上游**: <https://github.com/team-charls/charls>，BSD-3-Clause；
  Copyright (c) 2007, Jan de Vaan and Victor Derks。
- **许可全文**: [`LICENSES/BSD-3-Clause-CharLS.txt`](LICENSES/BSD-3-Clause-CharLS.txt)。

### 1.6 JsonDataObjects

- **文件**: `dep/Z.Delphi.JsonDataObjects.pas`（被 `Z.DFE.pas`、`Z.Json.pas` 间接使用）。
- **版权**: Copyright (c) 2015-2016 Andreas Hausladen。
- **许可**: MIT License（文件头已包含完整 MIT 文本）。
- **许可全文**: [`LICENSES/MIT.txt`](LICENSES/MIT.txt)。

### 1.7 mbed TLS Blowfish 移植

- **文件**: `dep/Z.Cipher.imp_TBlowfish.inc`（被 `Z.Cipher.pas` 引用）。
- **来源/版权**: mbed TLS（ARM Limited）Blowfish 实现；文件注释说明 F 函数逐字移植自 mbed TLS。
- **许可**: Apache-2.0；许可全文 [`LICENSES/Apache-2.0.txt`](LICENSES/Apache-2.0.txt)。
- **说明**: 保留 ARM Limited / mbed TLS 归属与 Apache-2.0 文本；如分发二进制，按 Apache-2.0 要求随附
  本许可文本与任何修改说明（修改日期：2026 年，Z 框架 Pascal 适配）。

### 1.8 Independent JPEG Group（IJG）JPEG 实现

- **文件**: `dep/Z.MemoryRaster.JPEG.DICT.pas` 及相关 `Z.MemoryRaster.JPEG.*` 单元。
- **版权**: Copyright (C) 1991-1998, Thomas G. Lane；Pascal 翻译/整理部分保留 Nils Haeck（SIMDesign）
  及 Z 框架作者的修改记录。
- **许可**: Independent JPEG Group License；要求源码分发保留版权/免责声明，二进制分发在文档中注明
  “this software is based in part on the work of the Independent JPEG Group”。
- **许可全文**: [`LICENSES/IJG.txt`](LICENSES/IJG.txt)。

### 1.9 libwebp 参考实现派生部分（`Z.MemoryRaster.WEBP.*`）

- **文件**: `dep/Z.MemoryRaster.WEBP.pas` 及其 `Z.MemoryRaster.WEBP.*.inc`
  （`BitReader`、`VP8Tables`、`Huffman`、`Container`、`VP8`、`VP8L`、`VP8Enc`、`Encode`、
  `Alpha`、`Common`、`Raster`）。文件注释明确说明位读取、Huffman/VP8 表、变换或编码流程参照/镜像
  libwebp 参考实现，部分表要求与参考实现逐字节一致。
- **版权**: Copyright (c) 2010, Google Inc. All rights reserved.
- **许可**: BSD-3-Clause；许可全文 [`LICENSES/BSD-3-Clause-libwebp.txt`](LICENSES/BSD-3-Clause-libwebp.txt)。
- **说明**: 不得使用 Google 名称背书；源码分发保留版权与免责声明。

### 1.10 FastMD5 / MD5_Transform-x64 汇编实现

- **文件**: `dep/Z.MD5.pas`、`dep/Z.MD5_32.obj`、`dep/Z.MD5_64.obj`，以及 `Z.Define.inc` 中的
  `FastMD5` 开关说明。
- **来源/版权**:
  - 32 位算法：Peter Sawatzki；后经 PassByYou888/FastMD5 整理；
  - 64 位与 Rtlabs 版本：Copyright (C) 2018-2020 Ritlabs, SRL；Copyright (C) 2020-2025 Maxim Masiutin；
  - 项目：<https://github.com/PassByYou888/FastMD5>、<https://github.com/maximmasiutin/MD5_Transform-x64>。
- **许可**: MD5_Transform-x64 为 **MPL-2.0 或 LGPL-3.0-or-later** 双许可；本仓库按
  LGPL-3.0-or-later 条款使用，以保持与 GPL-3.0-or-later 的整体兼容。
- **许可全文**: [`LICENSES/LGPL-3.0.txt`](LICENSES/LGPL-3.0.txt)。

### 1.11 已替换 / 已清除来源风险的文件

- `dep/Z.AES.pas`：原文件头称基于 EldoS / Alexander Ionov 的旧实现且未附带许可；
  已于 2026-12-20 替换为独立编写的 AES-128/192/256 实现（FIPS-197），不包含第三方 AES 代码。
- `dep/Z.Int128.pas`：原文件头称基于 `eStreamSoftware/delphi-int128`（上游未提供 LICENSE 文件）；
  已于 2026-12-20 替换为独立编写的 128 位整数实现，不包含该上游代码。
- 替换后的两个单元由本仓库按 GPL-3.0-or-later 分发。

## 2. 仍需注意的来源/合规边界

1. **内置默认位图字体资源**
   - 文件：`dep/Z.MemoryRaster.Font.inc`、`dep/Z.MemoryRaster.Font.Data.inc`、
     `dep/MemoryRaster_DefaultFont.RES`（编译时由 `Z.MemoryRaster.Font.inc` 的 `{$RESOURCE}` 引用）。
   - 现状：生成自 `<core-lib>\zAI\FontBuild` 的 `LittleFont.zfont` 位图字体缓存，仓库内没有记录原始字体名称与
     字体许可。它是低分辨率位图字体图集，但为审慎起见，在商业发布前应补充原字体许可证明，或改用
     明确开源许可的字体重新生成并替换。
2. **Serpent / MARS / Twofish 等 AES 候选算法的参考实现提示**
   - `dep/Z.Cipher.imp_TSerpent.inc` 注释明确写明 S-box/数据路径取自 Anderson、Biham、Knudsen 的
     Serpent 官方参考实现（`serpent.c` / `serpentsboxes.h`）；`Z.Cipher.imp_TBlowfish.inc` 已按
     mbed TLS Apache-2.0 归属。Serpent 参考代码在源文件内没有单独许可声明，建议在正式商业发布前向
     上游确认其再分发条款，或改用完全独立编写的实现。
3. **x265 兼容性文字**
   - 本仓库只做码流/测试层面的兼容性说明，不包含 x265 源码；如未来引入任何来自 x265 的代码，
     GPLv2 与 GPLv3 的兼容性问题必须重新评估，不能直接混入本仓库。
4. **HEVC 专利**
   - H.265/HEVC 编码、解码与商用分发可能触及独立于 GPL 的专利许可；本仓库不提供专利授权或
     FTO（自由实施）分析，商业使用请咨询专业专利律师。

## 3. 维护规则

- 新增任何第三方代码、表或资源时，必须同时更新本文件和 `LICENSES/`，并在对应源文件保留原作者
  版权与许可提示。
- 禁止把来源不明或许可不兼容的代码（尤其 GPLv2-only 的 x265 代码）粘贴进本仓库。
- 本文档最后更新：2026-12-20。