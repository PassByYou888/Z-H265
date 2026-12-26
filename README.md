# Z-H265

> **Z 系开源项目导航**：本项目属于 Z 系开源生态。项目入口 [zpascal.net/capability/h265-codec.html](https://zpascal.net/capability/h265-codec.html) · 能力与下载总览 [zpascal.net](https://zpascal.net/) · 桌面工作台 [Z-Studio](https://zpascal.net/zstudio.html) · 开源主页 [GitHub @PassByYou888](https://github.com/PassByYou888) · 问题反馈 [Issues](https://github.com/PassByYou888/Z-H265/issues)

> 中文版：[README.md](README.md) | English version: [README_en.md](README_en.md)

> **开发理念：以人类为中心，借助 AI 的力量。** 老张的所有项目都坚持这一原则：离开 AI 之后，人类仍然可以胜任并接手现有的开发。例如，你现在使用一个仓库的代码继续开发，可以完全脱离 AI，依靠源码、文档和常规工程流程独立完成；AI 只是加速开发的力量，不是接手项目的门槛。

**一个纯 Pascal 的 H.265/HEVC IRAP 编解码库：Annex-B 裸流读写门面、16x16 CTB 帧内编码器与解码器、片级并行多线程编码/多线程解码、帧级批解码和 Win64 x64 SIMD 内核；仓库自带完整的 Z 系基础与光栅库依赖闭包，兼容 FPC 3.2.2 与 Delphi 13 语法，GPL-3.0-or-later 许可证。**

---

## 这个仓库有什么用

- **H.265 IRAP 帧内编码**：`TH265_Writer` 把 `TMRaster` 帧编码为 Annex-B 裸流（`.h265` / `.hevc`），接口形状对齐 `TFFMPEG_Writer` 与 `TH264_Writer`。每个访问单元是带独立 VPS/SPS/PPS 的帧内 IRAP 图像，默认关键图像 NAL 类型为 `IDR_W_RADL`（19），可通过 `KeyPictureNalType` 选择 `IDR_N_LP`（20）或 `CRA_NUT`（21）；支持恒定 QP（0..51）、SPS VUI 帧率、环路去块与 Beta/Tc 偏移、Cb/Cr 色度 QP 偏移、`PpsInitQpMinus26`；编码尺寸须为 16 的倍数（最小 16x16）。
- **H.265 解码与读写门面**：`TH265_Reader` 把 Annex-B 裸流载入内存并扫描 3/4 字节起始码，按 HEVC 访问单元边界为每个编码图像建索引，为每个可 Seek 的 IRAP 图像保存当时有效的 VPS/SPS/PPS 快照；逐帧解码为 `TMRaster`，支持按帧号 / 按秒 Seek、关键帧判断与 NAL 类型查询、`Fit` 缩放、拷贝或零拷贝读取，并从 SPS VUI 恢复帧率。底层 `TH265Decoder` 支持 8-bit 4:2:0、16x16 CTB、单/多 slice segment、CABAC 熵解码、残差解码、反变换、planar/DC/33 角度帧内预测与环路去块。
- **片级并行与多线程**：编码端支持 slice-parallel 多线程（每 N 行 CTB 组成一个独立 slice segment，各自拥有 slice header、CABAC 流与终止 bin），提供 `ThreadCount`（1..64）/ `MultithreadEnabled` / `AutoThreads` 自动线程池；解码端支持片级并行、持久工作线程池与帧级批解码（`DecoderThreadCount` / `DecoderMultithreadEnabled`），去块支持 `DeblockPictureMT`。单线程路径保持原串行行为，多线程输出与单线程逐 bit 一致。
- **x64 SIMD 与纯 Pascal 回退**：Win64 x64 目标自动链接 `h265_simd_x64.obj`、`h265_deblock_x64.obj`、`h265_xform_avx2.obj`（对应的 `h265_*.s` 汇编源随仓库提供）；其他平台自动编译纯 Pascal 路径，也可定义 `H265_NO_ASM` 在编译期关闭汇编。运行时可用 `H265_SIMD_FORCE_PASCAL=1` 及各族的 `NO_*` 环境变量做 A/B 对照，不重编即可切换。
- **自带依赖闭包，拿来就能编**：`src\` 之外只再需要 `dep\`。`dep\` 是 H.265 本体实际引用到的 Z 系基础库（`Z.Core`、`Z.PascalStrings`、`Z.UnicodeMixedLib`、`Z.MemoryStream`、`Z.Geometry*`、`Z.Status`、`Z.Json`、`Z.ZDB*` 等）、光栅库（`Z.MemoryRaster`、`Z.Agg`、内置字体资源、MD5 对象文件等）与共享颜色转换单元 `Z.h264.Common` / `Stats` / `Types` 的完整传递闭包，不依赖外部 DLL、不联网下载、不要求预装 Z 框架。
- **三台可运行实验台**：`_001_H265_ReaderWriterLab`（读写综合台，55 项自测）、`_002_H265_EncoderLab`（编码参数实验台，153 项自测）、`_003_H265_DecoderLab`（解码参数实验台，25 项自测）；三台均为 Lazarus / FPC LCL 工程，`-auto` 全部 PASS、退出码 0。
- **可修改、可集成**：纯源码交付，不依赖第三方编解码库或 FFmpeg 二进制；可只要 `src\` + `dep\`，也可只取 Reader 或 Writer 一侧的单元。`src\` 单元统一以 `H265.*` 命名，依赖库保留 `Z.*` 原名。

### 适用场景

- 需要在 FPC / Lazarus 或 Delphi 工程里内嵌一个源码可控、以帧内 IRAP 为主的 HEVC 编码器或解码器的桌面工具、批处理与命令行程序。
- 只需要 Annex-B `.h265` / `.hevc` 裸流读写，不想为这一项能力引入 FFmpeg、C 库或外部 DLL 的项目。
- 想直接拿到 `TMRaster` 像素帧、不需要自建 YUV 中转层的图像/视频实验与教学工程。
- 需要多 slice 流、片级并行编码、多线程解码或帧级批解码的轻量嵌入场景。

如果要解码普通网络视频（HEVC Main/Main10、B 帧、P 帧、10-bit）、封装 MP4/MKV、播放音频或做通用播放器，本仓库不承担这些职责，应选择 FFmpeg 或 [Z-MediaKit](https://github.com/PassByYou888/Z-MediaKit) 等完整体系；本仓库可作为其底层帧内 IRAP 编解码组件。

---

## 最小使用方式

```pascal
uses
  SysUtils, Z.MemoryRaster, H265.Writer, H265.Reader;

var
  W: TH265_Writer;
  R: TMRaster;
begin
  W := TH265_Writer.Create('out.h265');
  try
    W.QParam := 26;
    W.ThreadCount := 4;
    if W.OpenH265Codec(320, 240, 30, W.QParam) then
      begin
        // R 为 320x240 的 TMRaster 源帧；逐帧调用：
        // W.EncodeRaster(R);
        W.Flush; // 写完结并释放编码器；再次 Flush/CloseCodec/Destroy 幂等
      end;
  finally
    W.Free;
  end;
end;
```

```pascal
uses
  SysUtils, Z.MemoryRaster, H265.Reader;

var
  Rd: TH265_Reader;
  Raster: TMRaster;
begin
  Rd := TH265_Reader.Create('out.h265');
  try
    Rd.DecoderThreadCount := 4;
    Rd.DecoderMultithreadEnabled := True;
    if Rd.Opened then
      while Rd.NextFrame do
        if Rd.ReadFrame(Raster, True) then
          begin
            // 这里可以使用解码后的 Raster；Fit 预缩放用 Rd.ResetFit(W, H)
          end;
  finally
    Rd.Free;
  end;
end;
```

更完整的参数与属性见 `src\H265.Reader.pas`、`src\H265.Writer.pas`、`src\H265.Params.pas` 头部注释，以及三台实验台右侧的说明面板。

### 构建与演示

演示工程文件由 `pmmake`（Pascal Make / Z-PasMake：<https://github.com/PassByYou888/Z-PasMake>）生成，工程路径全部为相对路径：`OtherUnitFiles = "..;..\..\src;..\..\dep"`，exe 输出到 `demo\Binary\`，中间文件在 `demo\Temp\`（均被 `.gitignore` 排除）。

```bat
pmmake demo\pmmake.pms --build --mode=Release
lazbuild demo\_001_H265_ReaderWriterLab\_001_H265_ReaderWriterLab.lpi
demo\Binary\_001_H265_ReaderWriterLab.exe -auto
```

三台实验台都支持 `-auto`（或 `--auto`）：执行完整自测、保存 `_screen.png` 与 `<exe>_run.log`、关闭窗口并以自测结果作为退出码：

- `_001_H265_ReaderWriterLab.exe -auto`：读写门面综合台，55 项 PASS / 0 FAIL。
- `_002_H265_EncoderLab.exe -auto`：编码参数实验台，153 项 PASS / 0 FAIL。
- `_003_H265_DecoderLab.exe -auto`：解码参数实验台，25 项 PASS / 0 FAIL。

当前仓库只有 3 个 Lazarus `.lpr`，因此 `demo\pmmake.pms` 生成 3 个 `.lpi`，暂无 `.dproj`（脚本保留 `kinds = both`，以后新增 `.dpr` 会自动生成对应 `.dproj`）。演示代码是 LCL 工程，只随 Lazarus / FPC 构建；`src\` + `dep\` 本身是纯 Pascal 单元，可供 Delphi 工程直接引用。

---

## 项目状态与边界

- **核心能力**：✅ 8-bit 4:2:0 帧内 IRAP 编码（VPS/SPS/PPS + slice + CABAC + 残差 + 帧内预测 + 去块）、IRAP 子集解码（单/多 slice、planar 输出）、Annex-B 裸流读写门面、访问单元索引与 Seek、Fit / 零拷贝读取、片级并行多线程编码与多线程解码、帧级批解码、Win64 x64 SIMD 内核。
- **编译器与平台验证**：✅ FPC 3.2.2（Windows x64，Lazarus Release）：CodeBuilder 导出后 `pmmake` 基线编译 3/3 通过，PRP 改名后再次编译 3/3 通过，三台 `-auto` 自测 55 / 153 / 25 全部 PASS、0 FAIL、exit 0，`pmmake` 幂等（`corrected=0 kept=3`）。⚠️ 本次导出的仓库快照未用 Delphi 13 `dcc64` 单独复测。✅ Linux x86_64（FPC 3.2.2，2026-12-24）：`src` + `dep` 编译通过，控制台冒烟 `tests/linux_smoke/smoke_h265_linux.pas` 完成 128×128 4 帧（每帧 IDR，QP 26）编码→解码回环（单 slice / 固定 4 slice / 自动线程三种模式，平均亮度误差 1.25 / 1.22 / 1.24 LSB，exit 0）；LCL GUI demo 未在 Linux 构建。⚠️ 其他非 Win64 / ARM / 移动端走纯 Pascal 路径但未实测，需自行验证。
- **能力边界**：编码器仅输出帧内 IRAP 图像（IDR_W_RADL / IDR_N_LP / CRA_NUT 可选），每次 `EncodeRaster` 都是一个独立可解码的访问单元，`gop` / `bFrame` 参数仅为调用形状兼容保留，`BFrameSupported = False`、有效 `Gop = 1`；不支持 HEVC Main/Main10、P/B 帧编码、10-bit、4:2:2/4:4:4、tiles/WPP、PCM/Transquant bypass、conformance window 裁剪；编码尺寸须为 16 的倍数。Reader 是访问单元索引 + 按需解码模型，不是流式播放器；不含 MP4/MKV 封装、不含音频、不含网络协议栈。纯 Pascal 编码速度远低于 x265，高分辨率/高帧率场景请实测后再决定是否采用。x64 SIMD `.obj` 是 Win64 COFF，非 Win64 目标不能链接。
- **命名与依赖**：H.265 本体单元统一为 `H265.*`（含 `H265.*.inc`），以 `src\` 为唯一源码目录；`dep\` 是保留 `Z.*` 原名的 Z 系基础与光栅库闭包，其中 `Z.h264.*` 是共享颜色转换的 3 个依赖单元，属于闭包原样保留。
- **许可证提示**：本仓库整体按 GPL-3.0-or-later 发布。`src\` 中 `H265.CabacDec.Data.inc` 的 CABAC 表逐字来自 FFmpeg，部分解析/滤波/变换单元参照 FFmpeg HEVC 实现（LGPL-2.1-or-later）；`dep\` 还包含来自 Z-H264 的共享单元以及 AGG/AggPasMod、pascal_jls、CharLS、JsonDataObjects、mbed TLS Blowfish、IJG JPEG、libwebp 和 MD5 汇编等第三方/派生组件。逐项归属与许可全文见 [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md) 和 [`LICENSES/`](LICENSES/)。本仓库不包含 x265 源代码。

### 授权与法律风险自评清单（使用前必读）

> 本仓库已尽力核对来源、补齐第三方归属并披露已知问题，但**作者不是律师，以下内容不是法律意见，也不构成“权利无瑕疵”担保**。是否采用、是否能用于你的场景，请根据用途（个人 / 内部使用 / 开源发布 / 闭源商业软件 / 应用商店 / 硬件产品）、分发地区和是否需要修改闭源，自行判断或咨询专业律师。

- **GPL-3.0-or-later 义务**：仓库整体按 GPLv3-or-later 发布；`src\` 含 FFmpeg 派生部分，`dep\` 含 GPL/LGPL/第三方组件。分发源码、修改版或二进制（含静态链接到你的程序）时，通常需要按 GPLv3 提供完整对应源码、保留版权与许可声明并标明修改；不能把本仓库直接改成 MIT 或闭源专有许可。若计划闭源分发，请先评估是否接受 GPL 传染性，或另行重写/替换受限部分。
- **第三方组件许可**：FFmpeg 派生（LGPL-2.1-or-later）、Z-H264（GPL-3.0-or-later）、AGG 2.4、MIT、BSD-3-Clause、Apache-2.0、IJG、LGPL-3.0-or-later 等，清单见 `THIRD_PARTY_NOTICES.md`。分发时保留 `THIRD_PARTY_NOTICES.md` 与 `LICENSES\` 全文及源文件版权头；若修改第三方文件，按对应许可要求保留修改说明。不同组件义务不同，请逐项核对。
- **尚未完全核实的来源（诚实提示）**：① 内置默认位图字体资源 `dep\MemoryRaster_DefaultFont.RES` 等由内部字体缓存构建流程生成，仓库未记录原字体名称与许可；② `dep\Z.Cipher.imp_TSerpent.inc` 注释称参考 Anderson/Biham/Knudsen 的 Serpent 官方实现，但源文件没有单独许可文本（MARS/Twofish 同类问题也建议复核）。这两项**尚未清零**。商业发布前建议：补查原字体与参考实现许可、替换为许可明确的自制字体/独立实现，或交由律师评估风险。若你的用途要求授权链条完全可证，请不要直接使用这些文件。
- **HEVC 专利**：H.265/HEVC 不是免版税标准；仓库未做专利检索/FTO，也不授予任何专利许可（Access Advance、Via LA 等专利池与独立专利权人可能主张专利）。商业分发编码器/解码器（尤其应用商店、硬件或收费产品）前，请自行做专利检索或咨询专利律师；需要免版税替代时考虑其他编解码方案。
- **无担保与责任限制**：按“现状”提供，不提供明示或暗示担保；详见 `LICENSE`。自行编译并验证实际场景、平台、码流兼容性与性能；自行承担使用与分发风险。

**快速自评**：① 你会分发源码或二进制吗？→ 先准备 GPLv3 对应源码与第三方声明。② 你要闭源/静态链接吗？→ 先确认能否接受 GPLv3 与 LGPL 义务。③ 你是商业/应用商店/硬件分发吗？→ 先评估 HEVC 专利，并处理上方两项“尚未完全核实”的来源。④ 不接受上述任一风险？→ 请不要使用或分发本仓库，或先完成替换/授权后再用。

---

## 算法、著作权、专利与许可说明

> 本节不是法律意见。商业使用请结合所在法域咨询专业律师。

- **著作权与许可**：本仓库的 `src\`（除下方列出的 FFmpeg 派生部分外）、`demo\`、`source-data\` 与项目文档由作者（老张 / PassByYou888）编写，按根目录 [`LICENSE`](LICENSE) 的 **GNU General Public License v3.0 or later** 发布（Copyright (C) 2026 老张）。`dep\` 中既有作者编写/整理的 Z 系适配代码，也包含第三方组件与上游派生部分：FFmpeg 的 CABAC 查表与 HEVC 参考实现（LGPL-2.1-or-later）、Z-H264 共享单元（GPL-3.0-or-later）、AGG/AggPasMod、pascal_jls（MIT）、CharLS（BSD-3-Clause）、JsonDataObjects（MIT）、mbed TLS Blowfish（Apache-2.0）、IJG JPEG、libwebp（BSD-3-Clause）和 FastMD5/MD5_Transform 汇编（LGPL-3.0-or-later 选项）。这些部分的版权归各自作者，完整清单、文件对应关系与许可全文见 [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md) 和 [`LICENSES/`](LICENSES/)。`dep/Z.AES.pas` 与 `dep/Z.Int128.pas` 已于 2026-12-20 替换为独立编写的实现，不再含来源不明代码。x265 仅作为兼容性/测试对照名称出现，本仓库不含其源码。GPLv3 要求分发（包括二进制分发）时提供对应源码并沿用 GPLv3 许可并保留第三方版权/许可声明；如需要宽松许可证版本，必须替换上述查表、参考实现与受 GPL/LGPL 约束的部分，本仓库未做这种剥离。
- **格式与实现**：实现的是 ITU-T H.265 / ISO/IEC 23008-2（HEVC）的帧内 IRAP 子集与 Annex-B 字节流格式。ISO/IEC 标准文本本身受著作权保护，本仓库未附带规范文本；源码中的量化表、CABAC 状态表、扫描表、变换矩阵等为互操作所需的规范定义数值。x64 SIMD 目标文件由仓库内汇编源在 Win64 环境生成/随仓库提供。
- **算法**：CABAC 算术编解码、反量化与整数变换、planar/DC/角度帧内预测、残差扫描与环路去块均为公开的数学与工程方法；著作权保护具体代码表达，不延及抽象算法或格式思想，不同法域认定不同。
- **专利**：H.265 / HEVC 不是免版税标准。Access Advance、Via LA（HEVC / VVC 等专利池）及其他独立许可方管理大量 HEVC 专利；专利具有地域性和时效性，改进专利或延续案可能仍有效。商业分发 HEVC 编码器或解码器（尤其硬件产品或应用商店软件）在部分国家/地区可能需要取得专利许可；作者未做专利检索或 FTO 分析，也不提供任何专利许可（GPLv3 仅涉及代码著作权）。商业发布前请自行检索或咨询律师；需要免版税替代时可考虑作者的其他编解码仓库。
- **名称与标识**：`Z-H265`、`H.265`、`HEVC`、`ITU-T H.265`、`ISO/IEC 23008-2`、`FFmpeg`、`x265` 等名称仅用于说明格式兼容性与来源，不代表 ITU-T、ISO/IEC、Access Advance、Via LA、FFmpeg 或 x265 的官方认证、赞助或背书。
- **无担保**：本项目按“现状”提供，不提供任何明示或暗示担保，使用风险由使用者自行承担，详见 [`LICENSE`](LICENSE)。

---

## 许可证

**GPL-3.0-or-later** —— 可自由使用、复制、修改、分发，分发衍生作品或二进制时须沿用 GPLv3 并提供对应源码，同时保留本仓库及第三方版权/许可声明（见 [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md) 与 [`LICENSES/`](LICENSES/)）。由于包含 FFmpeg 派生部分、Z-H264 共享单元、LGPL/MPL/Apache/BSD/MIT/IJG/AGG 组件及内置字体资源，本仓库不能直接改写为 MIT 等单一宽松许可；第三方许可全文仍适用于各自组件。全文见 [`LICENSE`](LICENSE)。

---

## 依赖与仓库结构

- `src\` —— H.265 本体（25 个文件）：16 个 `.pas`、3 个 `.inc`、3 个 Win64 COFF `.obj`、3 个 GNU as `.s`。
- `dep\` —— 依赖闭包（305 个文件）：197 个 `.pas`、105 个 `.inc`、2 个 `.obj`、1 个 `MemoryRaster_DefaultFont.RES`。
- `demo\` —— 三台 Lazarus/FPC 实验台、`pmmake.pms` 与 `screenshots\` 截图目录。
- `source-data\` —— CodeBuilder 配置、PRU 任务单与 OX2 工作区/执行模型。
- 根目录 —— `README.md`、`README_en.md`、`llms.txt`、`LICENSE`（GPL-3.0-or-later 全文与上游归属说明）、`THIRD_PARTY_NOTICES.md`（第三方来源、版权与许可清单）、`LICENSES/`（第三方许可全文：LGPL/MIT/BSD/Apache/IJG/AGG）、`.gitignore`。

**为什么需要 `dep\`**：`src\` 的 Reader / Writer 直接面对 `TMRaster` 与 `TPlanarImage`，依赖 `Z.MemoryRaster` 光栅库做图像读写与缩放；光栅库又依赖 `Z.Core`、`Z.PascalStrings`、`Z.UnicodeMixedLib`、`Z.MemoryStream`、`Z.Geometry2D/3D`、`Z.Status`、`Z.Agg` 等 Z 系基础单元。`H265.Image_LIB` 的 YV12 / Raster 转换还复用了共享的 `Z.h264.Common`（并传递引用 `Z.h264.Stats` / `Z.h264.Types`），所以 `dep\` 内保留这 3 个 `Z.h264.*` 原文件，不重命名、不重复造轮子。`dep\` 是按编译期真实引用关系（`uses` + `{$I}` + `{$L}` + `{$RESOURCE}`）算出的传递闭包，包含全部 `.inc`、MD5 对象文件与内置字体资源（`Z.MemoryRaster.Font.inc` 通过 `{$RESOURCE}` 引用）。详见 [`dep/README.md`](dep/README.md)。

**编译路径**：把 `src\` 与 `dep\` 同时加入单元搜索路径即可（Lazarus 的 `OtherUnitFiles` / 命令行 `-Fu`，Delphi 的 Library Path 或 `-U`）；`{$I ..\dep\Z.Define.inc}`、`{$I H265.Tables.Data.inc}` 等 include 指令按源文件所在目录相对解析，不需要额外 include 搜索路径。`H265.Simd.pas` 只在 `MSWINDOWS` + `CPUX64` 目标定义 `H265_X64_ASM` 并链接 COFF 对象，其他目标自动走纯 Pascal 路径；可在命令行定义 `H265_NO_ASM` 强制走纯 Pascal 路径做对照。

**核心单元一览**：`H265.Reader` / `H265.Writer`（裸流读写门面）、`H265.Encoder` / `H265.Decoder`（编解码主循环与线程池）、`H265.Params`（VPS/SPS/PPS 与 slice header）、`H265.CABAC` + `H265.CabacDec.Data.inc`（CABAC 引擎与查表）、`H265.Residual`（残差系数语法）、`H265.Transform` + `H265.Tables` + `H265.Tables.Data.inc` + `H265.Tables.Idct.inc`（整数变换与表）、`H265.IntraPred` / `H265.InterPred`（帧内/帧间预测）、`H265.Deblock`（环路去块）、`H265.Simd`（SIMD 调度与纯 Pascal 回退）、`H265.BitStream`、`H265.Types`、`H265.Image_LIB`。

---

## 相关项目：Z 系音视频技术体系

Z 系音视频技术体系由**音视频应用框架**、**基础视频支持库**和**基础音频支持库**组成。各仓库之间**没有强制代码依赖**，都能单独复制使用；但在技术体系上它们同属一个整体，由上层应用框架把编解码库集结成一套完整的纯 Pascal 媒体栈。

- **音视频应用框架（上层，集结编解码库）**
  - **[Z-MediaKit](https://github.com/PassByYou888/Z-MediaKit)** —— 纯 Pascal 音视频容器、播放与流媒体框架：原生完成 MP4 / MKV / FLAC 的封装与解封装，调度 H.264 / H.265 视频编解码与 MP3 / AAC / FLAC / Opus 音频编解码（在 `dep/` 中以 `Z.*` 原名随库提供），支持 RTSP / RTMP 推流拉流和以音频为主时钟的原生播放器。
  - **[MiniAudioPortPascal](https://github.com/PassByYou888/MiniAudioPortPascal)** —— 应用级 Pascal 音频框架：把 MP3 / AAC / FLAC / Opus 四个基础音频编解码库（以 `MA.MP3.*` / `MA.AAC.*` / `MA.FLAC.*` / `MA.Opus.*` 形态）连同 MiniAudio 引擎、播放与采集、混音和空间音效集结为一套统一的 `MA.*` 音频栈。
- **基础视频支持库（视频编解码，独立仓库）**
  - **[Z-H264](https://github.com/PassByYou888/Z-H264)** —— 纯 Pascal H.264 Baseline 编解码库：Annex-B 裸流读写门面、片级并行多线程编码、多线程解码、Win64 x64 SIMD，GPL-3.0-or-later。
  - **[Z-GIF](https://gitee.com/passbyyou888/Z-GIF)** —— 纯 Pascal GIF87a/GIF89a 编解码库：完整 LZW、精确/中位切分 256 色量化、Floyd-Steinberg 抖动、透明、隔行、delta 动画优化、逐帧合成、TMRaster 门面，GPL-3.0-or-later。
  - **[Z-H265](https://github.com/PassByYou888/Z-H265)** —— 纯 Pascal H.265/HEVC 帧内 IRAP 编解码库：Annex-B 裸流读写门面、16x16 CTB 帧内编码与解码、片级并行多线程和帧级批解码、Win64 x64 SIMD，GPL-3.0-or-later。
- **基础音频支持库（音频编解码，四个库互不依赖）**
  - **[Z-MP3](https://github.com/PassByYou888/Z-MP3)** —— 独立的纯 Pascal MP3 编解码库（MPEG-1 Layer III 编码器 + 解码器，支持 WAV / ID3 / Xing-LAME）。
  - **[Z-AAC](https://github.com/PassByYou888/Z-AAC)** —— 独立的纯 Pascal AAC-LC 编解码库（支持 ADTS / M4A / WAV 读写）。
  - **[Z-Flac](https://github.com/PassByYou888/Z-Flac)** —— 独立的纯 Pascal 原生 FLAC 编解码库。
  - **[Z-Opus](https://github.com/PassByYou888/Z-Opus)** —— 独立的纯 Pascal Opus（CELT-only）与 Ogg Opus 编解码库。
- **构建工具**：**[Z-PasMake / pmmake](https://github.com/PassByYou888/Z-PasMake)** —— 上述仓库的演示工程统一由 pmmake 生成与构建。

**本仓库在体系中的位置**：本仓库（Z-H265）是**基础视频支持库**，只负责 H.265/HEVC 帧内 IRAP 视频编解码，不强制依赖其他编解码仓库。[Z-MediaKit](https://github.com/PassByYou888/Z-MediaKit) 的 `dep/` 带入了本仓库的 `Z.h265.*` 单元，用于容器封装、播放与流媒体；本仓库 `dep/` 中保留的 `Z.h264.Common` / `Stats` / `Types` 来自同属**基础视频支持库**的 [Z-H264](https://github.com/PassByYou888/Z-H264)，只承担共享颜色转换。音频侧由四个**基础音频支持库**（[Z-MP3](https://github.com/PassByYou888/Z-MP3)、[Z-AAC](https://github.com/PassByYou888/Z-AAC)、[Z-Flac](https://github.com/PassByYou888/Z-Flac)、[Z-Opus](https://github.com/PassByYou888/Z-Opus)）和音频应用框架 [MiniAudioPortPascal](https://github.com/PassByYou888/MiniAudioPortPascal) 承担，并与本仓库在 Z-MediaKit 中汇合。

---

## 技术体系构成

按项目源码文件归类：

- H.265 / HEVC 视频编解码体系（S14）
- 渲染与图形体系（S09）
- 基础库体系（S01）

---

## 代码量统计

- 代码行（非空、非注释）：228,447 行
- 物理行：294,744 行
- 代码文件：331 个
- 语言构成：Pascal 227,113 行（99.4%）；ASM 1,334 行（0.6%）
- 统计口径：代码行为非空且非注释行，不统计二进制、窗体与工程描述文件。

---

## AI 重生成成本假设估算

> 说明：本仓库代码不一定是全部由 AI 生成，很多可能由人工编写；以下仅为“如果本项目全部代码由 AI 从零重新生成”的假设性估算，不代表实际发生费用。价格按 2026 年 12 月 API 标价（1 美元 ≈ 7.1 元人民币）；假设白天工作（不使用 DeepSeek 夜间空闲折扣），按统计学估算，平均每个项目会失败 3 次以上；这里按 3 次失败保守计算（1 次成功 + 3 次失败重试，共 4 次尝试），每轮尝试按源码 token 的输入 5 倍、输出 2 倍计算，不含缓存与 Batch 折扣。
>
> 所有项目都不是凭空造出来的，而是在反反复复的失败、跌倒与重试中不断尝试做出来的，这也是 AI 智能体开发项目的常态。在智能体与 AI 时代普及之前，作者经常推翻自己的设计与架构；每一次推翻都是一次进步，每一次推翻也都是从头再来。大家可以从 ZServer4D，以及从 ZNet 到 ZNetV2 等项目的演进中看到这种蛛丝马迹。

- 源码规模：约 2,747,202 tokens（按 3.34 字符/token 抽样换算）
- 假设 token 消耗：输入约 54,944,040 tokens、输出约 21,977,616 tokens
- DeepSeek（deepseek-v4-pro 白天价）：约 ¥1,088（$153）
- Claude（Claude Sonnet 5.5/5.6）：约 ¥2,341（$330）
- GPT（GPT-6.2 Sol）：约 ¥2,341（$330）

---

## 全部 Demo 界面截图

以下截图来自三台 Lazarus / FPC 实验台的 `-auto` 自测运行，已用仓库配套光栅库（MemoryRaster）转为质量 50 的 JPG，保存在 `demo\screenshots\`。

**_001_H265_ReaderWriterLab**：H.265 读写门面综合实验台，录制 / 播放 / 打开 `.h265` 裸流，支持逐帧步进（每帧均为独立 IDR）、Fit 缩放，内置 55 项自测。

![](demo/screenshots/_001_H265_ReaderWriterLab.jpg)

**_002_H265_EncoderLab**：编码参数实验台，逐项调节尺寸、帧率、帧数、QP、环路去块、色度偏移、关键图像 NAL 类型与多线程参数，并可回读校验 PSNR，内置 153 项自测。

![](demo/screenshots/_002_H265_EncoderLab.jpg)

**_003_H265_DecoderLab**：解码参数实验台，逐帧解码与 Seek、解码去块开关与偏移、缩放与拷贝模式、多线程与批解码开关，内置 25 项自测。

![](demo/screenshots/_003_H265_DecoderLab.jpg)

---

## 关于作者

**老张（QQ: 600585）**

把 Z 系里积累的纯 Pascal H.265/HEVC IRAP 编解码器、读写门面、多线程编码/解码与实验台整理成一个自足仓库：不剥离 Z 系基础与光栅库依赖，克隆下来就能编译、运行、改参数。

欢迎提 Issue、PR 或直接拿去集成。采用前请务必自行编译并验证你的实际场景；涉及 HEVC 专利与上游查表来源时请遵守 GPLv3 与当地法律要求。

**2026**，持续维护中。
