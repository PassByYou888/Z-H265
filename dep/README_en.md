# dep — dependency directory notes

> Chinese version: [README.md](README.md) | English version: [README_en.md](README_en.md)

This directory is not an optional sample dependency: it is the minimal transitive closure required to compile the H.265 codec in `src\` and run the demos, containing **305 files** (197 `.pas`, 105 `.inc`, 2 `.obj`, 1 `.RES`). It is collected from the Z-framework base library and the raster library using real compile-time references (`uses` + `{$I}` + `{$L}` + `{$RESOURCE}`, with `.inc` files scanned recursively), keeping the original `Z.*` file names and encodings unchanged.

## Why the H.265 codec needs this directory

- `src\H265.Reader.pas`, `src\H265.Writer.pas`, and `src\H265.Image_LIB.pas` use `TMRaster`, `TPlanarImage`, and related types, which come from the `Z.MemoryRaster` raster library (including `Z.MemoryRaster.*`, `Z.Agg.*`, and the built-in font resource).
- `Z.h264.Common.pas` (together with `Z.h264.Stats.pas` and `Z.h264.Types.pas` it references) provides the shared YV12 ↔ Raster colour conversion and pixel helpers; `H265.Image_LIB.pas` directly does `uses Z.h264.Common`. These 3 files come from the sibling Z-H264 project and are kept unchanged in `dep\` as part of the closure instead of being renamed or reimplemented.
- The raster library in turn depends on Z-framework base units: core runtime and RTL adaptation, strings, streams, geometry, status/notify, JSON, compression/ciphers, ZDB2, MD5, and so on.
- `Z.Define.inc` is the shared switch/define file for Z units (cleaned for this repository: development-only local macros and private paths removed, required defines such as `SMALL_RASTER_FONT_Build_In` kept). Units include it with relative `{$I ...}` directives.
- The two `Z.MD5_*.obj` files are linked by `Z.MD5.pas` via `{$L .\...}`; the only raster resource, `MemoryRaster_DefaultFont.RES`, is referenced by `Z.MemoryRaster.Font.inc` via `{$RESOURCE}`. These binaries must stay in the same directory as their sources.
- Some raster-library `.inc` files include second-level `.inc` files from the same directory (for example `Z.MemoryRaster.WEBP.VP8Tables.inc`, `Z.MemoryRaster.Font.Data.inc`, `Z.MemoryRaster.MorphologySegmentation.BuildGeometryV1/V2.inc`). The closure now includes them recursively; there are no missing include gaps.

## Contents by purpose

| Group | Main files | Purpose |
|---|---|---|
| Build switches | `Z.Define.inc` | Platform/compiler/feature macros shared by Pascal units |
| Z core runtime | `Z.Core.pas` + `Z.Core.*.inc` (20), `Z.FPC.GenericList.pas`, `Z.Instance.Tool.pas` | Base types, threads/atomics/timers, generic lists, object base classes |
| Strings and utilities | `Z.PascalStrings.pas`, `Z.UPascalStrings.pas`, `Z.UnicodeMixedLib.pas`, `Z.MemoryStream.pas`, `Z.FragmentBuffer.pas`, `Z.HashList.Templet.pas`, `Z.ListEngine.pas`, `Z.TextDataEngine.pas`, `Z.Number.pas`, `Z.Int128.pas`, `Z.Parsing.pas`, `Z.UReplace.pas`, `Z.Expression.pas`, `Z.Cadencer.pas`, `Z.Notify.pas`, `Z.Status.pas`, `Z.Status.Exception_Helper.pas` | String/encoding conversion, memory streams, hash lists, parsing, status output |
| Geometry and math | `Z.Geometry2D.pas`, `Z.Geometry3D.pas`, `Z.Geometry.Low.pas`, `Z.Geometry.*.inc`, `Z.Line2D.Templet.pas`, `Z.OpCode.pas`, `Z.BulletMovementEngine.pas`, `Z.Snappy_Pas.pas` | 2D/3D geometry types and rectangle/scaling math |
| Data and serialization | `Z.Json.pas`, `Z.Json_*.inc`, `Z.Delphi.JsonDataObjects.pas`, `Z.ZDB2.pas`, `Z.DFE.pas`, `Z.Compress.pas`, `Z.LZ4_Pas.pas` | Runtime configuration, compression and object stream dependencies |
| Hashing and ciphers | `Z.MD5.pas`, `Z.MD5_32.obj`, `Z.MD5_64.obj`, `Z.AES.pas`, `Z.Cipher.pas` + `Z.Cipher.*.inc` | Checksums and internal security dependencies |
| Shared H.264 helpers (3 files) | `Z.h264.Common.pas`, `Z.h264.Stats.pas`, `Z.h264.Types.pas` | Colour conversion and base types reused by `H265.Image_LIB`; from Z-H264, original names kept |
| Raster library (MemoryRaster) | `Z.MemoryRaster.pas`, `Z.MemoryRaster.*.pas/.inc`, `Z.MemoryRaster.JPEG.*`, `Z.MemoryRaster.PNG.*`, `Z.MemoryRaster.WEBP.*`, `Z.JLS.*`, `MemoryRaster_DefaultFont.RES` | Image container, scaling, pixel formats, PNG/JPEG/WEBP/JPEG-LS codecs and built-in font |
| Vector rendering (Agg) | `Z.Agg.*.pas/.inc` (about 100 files) | Vector/filter/pixel-format backend for MemoryRaster |
| Other referenced units | `Z.DrawEngine.pas`, etc. | Units referenced by the raster library or samples |

> `dep\` is the H.265 dependency-closure snapshot. It does not include the `H265.*` codec units already in `src\` or the abandoned `Z.DrawEngine.H265.pas` display bridge. The 3 `Z.h264.*` files are retained only as compile-time dependencies for shared colour conversion/stats/types, not as the H.264 codec.

## How to configure the compiler

Add both directories to the **unit search path**:

- Lazarus: set the project's `OtherUnitFiles` to `..;..\..\src;..\..\dep` (relative to each project under `demo\`); the generated `.lpi` files already contain these three entries.
- FPC command line: `-Fu<repo>\src -Fu<repo>\dep` (use normal local paths as required by the compiler).
- Delphi: add `src` and `dep` to the project Search Path or global Library Path (`-U`).

No extra include search path is needed: include directives in `src\` are written as `{$I ..\dep\Z.Define.inc}` plus same-directory `{$I H265.Tables.Data.inc}` / `{$I H265.Tables.Idct.inc}`, and units in `dep\` write `{$I Z.Define.inc}`; all resolve relative to the source file's directory. `MemoryRaster_DefaultFont.RES` and `Z.MD5_*.obj` live in `dep\` and are located via the compiler's source-relative rules for `{$RESOURCE}` / `{$L}`; no copy to the output directory is required.

`H265.Simd.pas` defines `H265_X64_ASM` and links the 3 COFF `.obj` files from `src\` only on `MSWINDOWS` + `CPUX64` (FPC `CPUX86_64`); other targets automatically use the pure-Pascal path. Define `H265_NO_ASM` on the command line to force the pure-Pascal path. `Z.Define.inc` in `dep\` is adapted for both FPC 3.2.2 and Delphi 13; check conditional branches in `Z.Core` and the raster library before modifying it.

## Maintenance

- `dep\` is a dependency-closure snapshot, not a development entry for the Z main library. When upgrading the Z base or raster library, recompute the closure from the Z mother tree and replace this directory as a whole instead of editing individual units here.
- Units in `dep\` include author-adapted Z-framework code, the 3 shared `Z.h264.*` units from Z-H264, and third-party or upstream-derived components (FFmpeg tables/reference-derived logic, AGG/AggPasMod, pascal_jls, CharLS, JsonDataObjects, mbed TLS Blowfish, IJG JPEG, libwebp, FastMD5/MD5_Transform assembly, etc.); copyrights remain with their respective owners and each component keeps its own license. See [`THIRD_PARTY_NOTICES.md`](../THIRD_PARTY_NOTICES.md) and [`LICENSES/`](../LICENSES/) for the per-file inventory and full license texts. This repository is distributed under GPL-3.0-or-later in the root `LICENSE`; `Z.AES.pas` and `Z.Int128.pas` were replaced with independent implementations on 2026-12-20.
- The file list comes from real compile references. If a new unit in `src\` pulls in another Z unit, add the corresponding `.pas` / `.inc` / resource to `dep\` and run a full `pmmake` build again.