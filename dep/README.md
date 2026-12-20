# dep —— 依赖目录说明

> 中文版：[README.md](README.md) | English version: [README_en.md](README_en.md)

本目录不是可选的“示例依赖”，而是 `src\` 里 H.265 本体能够编译、demo 能够运行所需的最小传递闭包，共 **305 个文件**（197 个 `.pas`、105 个 `.inc`、2 个 `.obj`、1 个 `.RES`）。它来自 Z 系基础库与光栅库，按编译期真实引用关系（`uses` + `{$I}` + `{$L}` + `{$RESOURCE}`，并递归扫描 `.inc` 中的 include）计算得出，保留 `Z.*` 原文件名与原始编码，没有改名。

## 为什么 H.265 本体需要这个目录

- `src\H265.Reader.pas` / `src\H265.Writer.pas` / `src\H265.Image_LIB.pas` 直接使用 `TMRaster`、`TPlanarImage` 等类型，依赖光栅库 `Z.MemoryRaster`（含 `Z.MemoryRaster.*`、`Z.Agg.*` 与默认字体资源）。
- `Z.h264.Common.pas`（以及它引用的 `Z.h264.Stats.pas`、`Z.h264.Types.pas`）提供共享的 YV12 ↔ Raster 颜色转换与像素辅助，`H265.Image_LIB.pas` 直接 `uses Z.h264.Common`；这 3 个文件来自同源的 Z-H264 项目，按依赖闭包原样放在 `dep\`，不重命名也不重复实现。
- 光栅库又依赖 Z 系基础库：核心运行时与 RTL 适配、字符串、流、几何、状态与通知、JSON、压缩/加密、ZDB2、MD5 等。
- `Z.Define.inc` 是所有 Z 系单元的总开关与公共定义文件（已做面向本仓库的清洗，去掉开发期本地宏与私有路径，保留 `SMALL_RASTER_FONT_Build_In` 等编译所需定义），各单元通过相对路径 `{$I ...}` 引用。
- 2 个 `Z.MD5_*.obj` 由 `Z.MD5.pas` 通过 `{$L .\...}` 链接；唯一的栅格资源 `MemoryRaster_DefaultFont.RES` 由 `Z.MemoryRaster.Font.inc` 通过 `{$RESOURCE}` 引用。这些二进制必须和源码放在同一目录。
- 部分光栅库 `.inc` 还会继续包含同目录下的二级 `.inc`（例如 `Z.MemoryRaster.WEBP.VP8Tables.inc`、`Z.MemoryRaster.Font.Data.inc`、`Z.MemoryRaster.MorphologySegmentation.BuildGeometryV1/V2.inc`），本次已递归补齐，`Cant open include file` 类缺口为 0。

## 目录内容（按用途分组）

| 分组 | 主要内容 | 说明 |
|---|---|---|
| 编译开关 | `Z.Define.inc` | 平台、编译器、功能宏；Pascal 单元共用的定义入口 |
| Z 核心运行时 | `Z.Core.pas` + `Z.Core.*.inc`（20 个）、`Z.FPC.GenericList.pas`、`Z.Instance.Tool.pas` | 基础类型、线程/原子/定时器、通用列表、对象基础类 |
| 字符串与工具库 | `Z.PascalStrings.pas`、`Z.UPascalStrings.pas`、`Z.UnicodeMixedLib.pas`、`Z.MemoryStream.pas`、`Z.FragmentBuffer.pas`、`Z.HashList.Templet.pas`、`Z.ListEngine.pas`、`Z.TextDataEngine.pas`、`Z.Number.pas`、`Z.Int128.pas`、`Z.Parsing.pas`、`Z.UReplace.pas`、`Z.Expression.pas`、`Z.Cadencer.pas`、`Z.Notify.pas`、`Z.Status.pas`、`Z.Status.Exception_Helper.pas` | 字符串/编码转换、内存流、哈希列表、解析与状态输出 |
| 几何与数学 | `Z.Geometry2D.pas`、`Z.Geometry3D.pas`、`Z.Geometry.Low.pas`、`Z.Geometry.*.inc`、`Z.Line2D.Templet.pas`、`Z.OpCode.pas`、`Z.BulletMovementEngine.pas`、`Z.Snappy_Pas.pas` | 2D/3D 几何类型与矩形/缩放运算 |
| 数据与序列化 | `Z.Json.pas`、`Z.Json_*.inc`、`Z.Delphi.JsonDataObjects.pas`、`Z.ZDB2.pas`、`Z.DFE.pas`、`Z.Compress.pas`、`Z.LZ4_Pas.pas` | 运行时配置、压缩与对象流依赖 |
| 哈希与加密 | `Z.MD5.pas`、`Z.MD5_32.obj`、`Z.MD5_64.obj`、`Z.AES.pas`、`Z.Cipher.pas` + `Z.Cipher.*.inc` | 校验与内部安全依赖 |
| 共享 H.264 辅助（3 个） | `Z.h264.Common.pas`、`Z.h264.Stats.pas`、`Z.h264.Types.pas` | `H265.Image_LIB` 复用的颜色转换与基础类型；来自 Z-H264，保持原名 |
| 光栅库（MemoryRaster） | `Z.MemoryRaster.pas`、`Z.MemoryRaster.*.pas/.inc`、`Z.MemoryRaster.JPEG.*`、`Z.MemoryRaster.PNG.*`、`Z.MemoryRaster.WEBP.*`、`Z.JLS.*`、`MemoryRaster_DefaultFont.RES` | 图像容器、缩放、像素格式、PNG/JPEG/WEBP/JPEG-LS 编解码与内置字体 |
| 矢量渲染（Agg） | `Z.Agg.*.pas/.inc`（约 100 个） | MemoryRaster 的矢量/滤镜/像素格式后端 |
| 其他被引用单元 | `Z.DrawEngine.pas` 等 | 被光栅库或示例引用的配套单元 |

> 说明：`dep\` 是 H.265 的依赖闭包快照，不含 `src\` 里提供的 `H265.*` 编解码单元，也不含 `Z.DrawEngine.H265.pas` 显示桥；`Z.h264.*` 的 3 个文件只作为共享颜色转换/统计/类型的编译依赖保留，不是 H.264 编解码器。

## 编译时怎么设置

只需要把两个目录同时加入**单元搜索路径**：

- Lazarus：工程的 `OtherUnitFiles` 设为 `..;..\..\src;..\..\dep`（以 `demo\` 下各工程相对路径为例）；仓库内 `.lpi` 已由 `pmmake` 生成并包含这三项。
- FPC 命令行：`-Fu<仓库>\src -Fu<仓库>\dep`（若路径在同一盘符/本机目录下，按编译器要求使用普通路径）。
- Delphi：把 `src` 与 `dep` 加入工程 `Search Path` 或全局 Library Path（`-U`）。

不需要额外的 include 搜索路径：`src\` 中的 include 指令已统一写为 `{$I ..\dep\Z.Define.inc}` 与同目录的 `{$I H265.Tables.Data.inc}` / `{$I H265.Tables.Idct.inc}`，`dep\` 中的单元写 `{$I Z.Define.inc}`，两者都按“当前源文件所在目录”相对解析。`MemoryRaster_DefaultFont.RES` 与 `Z.MD5_*.obj` 位于 `dep\` 目录内，由 `{$RESOURCE}` / `{$L}` 按配合源码的搜索规则定位，不需要复制到输出目录。

`H265.Simd.pas` 只在 `MSWINDOWS` + `CPUX64`（FPC 的 `CPUX86_64`）目标定义 `H265_X64_ASM` 并链接 `src\` 中的 3 个 COFF `.obj`，其余目标自动使用纯 Pascal 路径；也可以命令行定义 `H265_NO_ASM` 强制走纯 Pascal 实现。`dep\` 中的 `Z.Define.inc` 已经为 FPC 3.2.2 与 Delphi 13 做过跨编译器宏适配；修改它前请先确认不会破坏 `Z.Core` 与光栅库的条件编译分支。

## 维护约定

- `dep\` 是依赖闭包快照，不是 Z 系主库的开发入口；升级 Z 系基础或光栅库时，从 Z 母体重新计算闭包并整体替换本目录，不在此处单独改单个单元的逻辑。
- `dep\` 内单元包含作者编写的 Z 系适配代码、来自 Z-H264 的 3 个 `Z.h264.*` 共享单元，以及第三方或上游派生组件（FFmpeg 表/参考实现、AGG/AggPasMod、pascal_jls、CharLS、JsonDataObjects、mbed TLS Blowfish、IJG JPEG、libwebp、FastMD5/MD5_Transform 汇编等）；版权归各自作者，并按各自许可使用。逐项清单与许可全文见仓库根目录 [`THIRD_PARTY_NOTICES.md`](../THIRD_PARTY_NOTICES.md) 和 [`LICENSES/`](../LICENSES/)。本仓库整体按根目录 `LICENSE` 的 GPL-3.0-or-later 分发；`Z.AES.pas` 与 `Z.Int128.pas` 已于 2026-12-20 替换为独立编写的实现。
- 本目录的文件清单来自实际编译引用；如果新增了 `src\` 单元并引入新的 Z 系单元，需要同步把对应 `.pas` / `.inc` / 资源补进 `dep\` 并重新跑一次全量 `pmmake` 编译。