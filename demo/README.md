# demo —— 三台 H.265 实验台

> 中文版：[README.md](README.md) | English version: [README_en.md](README_en.md)

本目录包含三台 Lazarus / FPC（LCL）实验台，用来验证和演示 `src\` + `dep\` 中的纯 Pascal H.265/HEVC IRAP 编解码库。界面与日志为英文，正文控件不小于 12pt；打开任意 `.h265` 或录制结果时，读写文件都放在 exe 同目录并以 exe 文件名作前缀。

| Demo | 用途 | `-auto` 自测 | 截图 |
|---|---|---|---|
| `_001_H265_ReaderWriterLab` | H.265 读写门面综合台：`Record 120 frames` 录制 320×240@30 qp26 的合成画面（每帧均为独立 IDR 访问单元，含 VPS/SPS/PPS）；`Play` / `Pause` 播放；`Open...` 打开任意 Annex-B `.h265`；`Prev frame` / `Next frame` 逐帧步进；`Fit: ON/OFF` 切换 Fit 缩放；`Self test` 运行内置检查 | 55 PASS / 0 FAIL | [`screenshots/_001_H265_ReaderWriterLab.jpg`](screenshots/_001_H265_ReaderWriterLab.jpg) |
| `_002_H265_EncoderLab` | 编码参数实验台：左侧可改 Width / Height / FPS / Frames / Slice QP、PPS init_qp_minus26、Cb/Cr QP offset、Deblock beta/tc div2、Key NAL type（19/20/21）、Loop filter、Threads / Multithread / Auto threads 等参数，右侧 `MemoDocs` 说明每项含义、范围、默认值与改法；`Encode clip` 编码 `<exe>_encoded.h265`，`Decode + verify` 用 Reader 回读并计算 PSNR，`Defaults` 恢复默认值，`Self test` 运行内置检查 | 153 PASS / 0 FAIL | [`screenshots/_002_H265_EncoderLab.jpg`](screenshots/_002_H265_EncoderLab.jpg) |
| `_003_H265_DecoderLab` | 解码参数实验台：`Generate sample` 生成样例 `.h265`；`Decode frame` / `Next frame` / `Prev frame` 逐帧解码；可调 Fit 缩放、Seek 帧号、解码去块开关与 beta/tc 覆盖、`Copy pixels` 拷贝/零拷贝、多线程批解码与线程数，`Self test` 运行内置检查 | 25 PASS / 0 FAIL | [`screenshots/_003_H265_DecoderLab.jpg`](screenshots/_003_H265_DecoderLab.jpg) |

## 构建与运行

演示工程由 `pmmake`（<https://github.com/PassByYou888/Z-PasMake>）从 `demo\pmmake.pms` 生成 / 矫正，工程只用相对路径：`OtherUnitFiles = "..;..\..\src;..\..\dep"`，exe 输出到 `demo\Binary\`，中间文件在 `demo\Temp\`（被根目录 `.gitignore` 排除）。仓库已提交生成好的 3 个 `.lpi`；重复运行 `pmmake` 是幂等的。

```bat
pmmake demo\pmmake.pms --dry-run
pmmake demo\pmmake.pms --build --mode=Release
lazbuild demo\_001_H265_ReaderWriterLab\_001_H265_ReaderWriterLab.lpi
demo\Binary\_001_H265_ReaderWriterLab.exe -auto
```

`-auto`（或 `--auto`）会无人工干预地跑完整内置自测、写出 `<exe>_run.log` 并抓取 `<exe>_screen.png`，然后关闭窗体并以自测结果作为退出码（通过为 0）。成功日志末尾会看到 `self test end: N passed, 0 failed`（`_001` 为 `UI smoke end: 55 passed, 0 failed (total)`，`_002` 为 `self test end: 153 passed, 0 failed`，`_003` 为 `self test end: 25 passed, 0 failed`）。三台 exe 均可单独复制到全新空目录运行，生成的 `.h265` / 日志 / 截图都落在 exe 同目录。

## 截图

三张质量 50 的 JPG 截图保存在 `demo\screenshots\`，并在根目录 `README.md` / `README_en.md` 末尾逐张带说明直接展示；这里只给出文件链接，不重复嵌图。

## 说明

- 三台实验台是 LCL 工程，只随 Lazarus / FPC 构建，不是 Delphi VCL 工程。
- 编码 / 解码库本身（`src\` + `dep\`）是纯 Pascal 单元，可供 Delphi 工程直接引用；详见根 README 与 `dep\README.md`。
- 重建工程或新增 `.dpr` 工程时，`pmmake.pms` 保留 `kinds = both`，会自动生成对应 `.dproj`。