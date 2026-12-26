# Z-H265

> **Z-series open-source navigation**: this project is part of the Z-series open-source ecosystem. Project entry [zpascal.net/capability/h265-codec.html](https://zpascal.net/capability/h265-codec.html) · Capability and download overview [zpascal.net](https://zpascal.net/) · Desktop workbench [Z-Studio](https://zpascal.net/zstudio.html) · GitHub [@PassByYou888](https://github.com/PassByYou888) · Feedback [Issues](https://github.com/PassByYou888/Z-H265/issues)

> Chinese version: [README.md](README.md) | English version: [README_en.md](README_en.md)

> **Development philosophy: human-centered, AI-assisted.** All of Lao Zhang's projects follow this principle: without AI, people can still competently take over and continue the existing development. For example, you can take a repository's code and carry on development completely independently of AI, relying on the source code, documentation and standard engineering workflows; AI is a force that accelerates development, not a barrier to taking over a project.

**A pure-Pascal H.265/HEVC IRAP codec library: an Annex-B elementary stream Reader/Writer facade, a 16x16-CTB intra encoder and decoder, slice-parallel multithreaded encoding and multithreaded decoding, frame-batch decoding, and Win64 x64 SIMD kernels; the repository ships the complete Z-framework base and raster-library dependency closure, builds with FPC 3.2.2 and Delphi 13 syntax, and is licensed under GPL-3.0-or-later.**

---

## What this repository is for

- **H.265 IRAP intra encoding**: `TH265_Writer` encodes `TMRaster` frames into an Annex-B elementary stream (`.h265` / `.hevc`) with an API shaped like `TFFMPEG_Writer` and `TH264_Writer`. Every access unit is an intra IRAP picture carrying its own VPS/SPS/PPS; the default key-picture NAL type is `IDR_W_RADL` (19), with `IDR_N_LP` (20) and `CRA_NUT` (21) selectable through `KeyPictureNalType`. It supports constant QP (0..51), SPS VUI frame timing, in-loop deblocking with Beta/Tc offsets, Cb/Cr chroma QP offsets, and `PpsInitQpMinus26`; coded dimensions must be multiples of 16 (minimum 16x16).
- **H.265 decoding and stream facade**: `TH265_Reader` loads an Annex-B elementary stream into memory, scans 3/4-byte start codes, indexes every coded picture as an access unit using HEVC access-unit boundary rules, and stores the active VPS/SPS/PPS snapshot for each seekable IRAP picture. It decodes frames into `TMRaster`, supports seek by frame index or seconds, key-frame checks and NAL type queries, Fit scaling, and copy or zero-copy reads, and recovers the frame rate from the SPS VUI. The low-level `TH265Decoder` handles 8-bit 4:2:0, 16x16 CTBs, single or multiple slice segments, CABAC entropy decoding, residual decoding, inverse transforms, planar/DC/33-angular intra prediction, and in-loop deblocking.
- **Slice parallelism and multithreading**: the encoder offers slice-parallel (sliced threads) encoding — each band of N CTB rows becomes an independent slice segment with its own slice header, CABAC stream, and terminate bin — with `ThreadCount` (1..64) / `MultithreadEnabled` / `AutoThreads`. The decoder supports slice-level parallelism, a persistent worker pool, and frame-batch decoding (`DecoderThreadCount` / `DecoderMultithreadEnabled`); deblocking has `DeblockPictureMT`. The single-thread path keeps the original serial behavior, and multithreaded output is bit-identical to it.
- **x64 SIMD with pure-Pascal fallback**: Win64 x64 builds automatically link `h265_simd_x64.obj`, `h265_deblock_x64.obj`, and `h265_xform_avx2.obj` (matching `h265_*.s` assembly sources are included). Other targets automatically compile the pure-Pascal path; define `H265_NO_ASM` at compile time to drop assembly even on Win64. Runtime switches `H265_SIMD_FORCE_PASCAL=1` and per-family `NO_*` environment variables give an A/B comparison without rebuilding.
- **Self-contained dependency closure**: besides `src\` only `dep\` is needed. `dep\` is the full transitive closure of Z-framework base units actually referenced by the codec (`Z.Core`, `Z.PascalStrings`, `Z.UnicodeMixedLib`, `Z.MemoryStream`, `Z.Geometry*`, `Z.Status`, `Z.Json`, `Z.ZDB*`, etc.), the raster library (`Z.MemoryRaster`, `Z.Agg`, the built-in font resource, MD5 object files), and the shared colour-conversion units `Z.h264.Common` / `Stats` / `Types`. No external DLLs, no downloads, no pre-installed Z framework.
- **Three runnable labs**: `_001_H265_ReaderWriterLab` (reader/writer workbench, 55 self-test checks), `_002_H265_EncoderLab` (encoder parameter lab, 153 checks), `_003_H265_DecoderLab` (decoder parameter lab, 25 checks). All three are Lazarus / FPC LCL projects; `-auto` passes with exit code 0.
- **Modifiable and integrable**: source-only delivery with no third-party codec library or FFmpeg binary. Take `src\` + `dep\`, or only the Reader or Writer side. Units in `src\` use the `H265.*` prefix; dependency units keep their original `Z.*` names.

### Typical uses

- Desktop tools, batch processors, and command-line programs that need an embeddable, source-controllable intra-IRAP HEVC encoder or decoder in FPC / Lazarus or Delphi.
- Projects that only need Annex-B `.h265` / `.hevc` elementary stream reading/writing and do not want FFmpeg, C libraries, or external DLLs.
- Image/video experiments and teaching projects that consume `TMRaster` frames directly without building a custom YUV bridge.
- Lightweight embedding scenarios needing multi-slice streams, slice-parallel encoding, multithreaded decoding, or frame-batch decoding.

If you need to decode ordinary Internet video (HEVC Main/Main10, B-frames, P-frames, 10-bit), mux MP4/MKV, play audio, or build a general player, this repository does not cover that scope. Use FFmpeg or a fuller stack such as [Z-MediaKit](https://github.com/PassByYou888/Z-MediaKit); this repository can serve as a low-level intra-IRAP codec component.

---

## Minimal usage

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
        // R is a 320x240 TMRaster source frame; for every frame call:
        // W.EncodeRaster(R);
        W.Flush; // finish writing and release the encoder; repeated Flush/CloseCodec/Destroy are idempotent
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
            // the decoded Raster is valid here; use Rd.ResetFit(W, H) for Fit scaling
          end;
  finally
    Rd.Free;
  end;
end;
```

See the header comments of `src\H265.Reader.pas`, `src\H265.Writer.pas`, and `src\H265.Params.pas`, plus the documentation panel in each lab, for the full parameter and property list.

### Build and demos

Demo project files are generated by `pmmake` (Pascal Make / Z-PasMake: <https://github.com/PassByYou888/Z-PasMake>) with relative paths only: `OtherUnitFiles = "..;..\..\src;..\..\dep"`, executables in `demo\Binary\`, intermediates in `demo\Temp\` (both ignored by `.gitignore`).

```bat
pmmake demo\pmmake.pms --build --mode=Release
lazbuild demo\_001_H265_ReaderWriterLab\_001_H265_ReaderWriterLab.lpi
demo\Binary\_001_H265_ReaderWriterLab.exe -auto
```

All three labs support `-auto` (or `--auto`): run the full self-test, save `_screen.png` and `<exe>_run.log`, close the window, and exit with the self-test result:

- `_001_H265_ReaderWriterLab.exe -auto`: reader/writer workbench, 55 PASS / 0 FAIL.
- `_002_H265_EncoderLab.exe -auto`: encoder parameter lab, 153 PASS / 0 FAIL.
- `_003_H265_DecoderLab.exe -auto`: decoder parameter lab, 25 PASS / 0 FAIL.

The repository currently contains 3 Lazarus `.lpr` projects, so `demo\pmmake.pms` generates 3 `.lpi` files and no `.dproj` (the script keeps `kinds = both`, so future `.dpr` projects get `.dproj` automatically). The demos are LCL projects and build only with Lazarus / FPC; `src\` + `dep\` are plain Pascal units usable directly from Delphi projects.

---

## Project status and limits

- **Core capabilities**: ✅ 8-bit 4:2:0 intra IRAP encoding (VPS/SPS/PPS + slice + CABAC + residual + intra prediction + deblocking), IRAP-subset decoding (single/multi-slice, planar output), Annex-B stream Reader/Writer facade, access-unit index and seek, Fit / zero-copy reads, slice-parallel multithreaded encoding and decoding, frame-batch decoding, and Win64 x64 SIMD kernels.
- **Compiler and platform verification**: ✅ FPC 3.2.2 (Windows x64, Lazarus Release): `pmmake` baseline builds 3/3 after CodeBuilder export, post-rename builds 3/3 after PRP, and `-auto` runs pass 55 / 153 / 25 with 0 FAIL and exit code 0; `pmmake` is idempotent (`corrected=0 kept=3`). ⚠️ This exported snapshot has not been re-checked separately with Delphi 13 `dcc64`. ✅ Linux x86_64 (FPC 3.2.2, 2026-12-24): `src` + `dep` compile, and the console smoke `tests/linux_smoke/smoke_h265_linux.pas` passes a 4-frame 128x128 (IDR per frame, QP 26) encode→decode round trip in three thread modes (single slice / fixed 4 slices / auto) with mean luma error 1.25 / 1.22 / 1.24 LSB, exit 0; the LCL GUI demos were not built on Linux. ⚠️ Other non-Win64 / ARM / mobile targets use the pure-Pascal path and are untested, so verify them yourself.
- **Capability limits**: the encoder emits only intra IRAP pictures (`IDR_W_RADL` / `IDR_N_LP` / `CRA_NUT` selectable); each `EncodeRaster` call is one independently decodable access unit. The `gop` / `bFrame` arguments exist only for call-shape compatibility; `BFrameSupported = False` and the effective `Gop = 1`. No HEVC Main/Main10, no P/B-frame encoding, no 10-bit, no 4:2:2/4:4:4, no tiles/WPP, no PCM/transquant bypass, no conformance-window cropping; coded dimensions must be multiples of 16. The Reader is an indexed, on-demand decoder, not a streaming player. No MP4/MKV muxer, no audio, no network stack. Pure-Pascal encoding is much slower than x265; benchmark before using it at high resolution or frame rate. The x64 SIMD `.obj` files are Win64 COFF and cannot be linked on other targets.
- **Naming and dependencies**: codec units use `H265.*` (including `H265.*.inc`) and live only in `src\`; `dep\` keeps the original `Z.*` names for the Z-framework base and raster library closure. The three `Z.h264.*` files are shared colour-conversion dependencies kept as part of that closure.
- **License note**: this repository is released under GPL-3.0-or-later. `H265.CabacDec.Data.inc` copies FFmpeg's generated CABAC tables verbatim and several parsing/filtering/transform units follow FFmpeg's HEVC implementation (LGPL-2.1-or-later). `dep\` also contains shared units from Z-H264 plus third-party/derived components including AGG/AggPasMod, pascal_jls, CharLS, JsonDataObjects, mbed TLS Blowfish, IJG JPEG, libwebp and MD5 assembly. See [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md) and [`LICENSES/`](LICENSES/) for the per-file inventory and full license texts. No x265 source code is included.

### Licensing and legal risk checklist (read before use)

> The repository has made a good-faith effort to audit provenance, add third-party notices, and disclose known gaps, but **the author is not a lawyer; this is not legal advice and is not a warranty that all rights are cleared**. Decide whether it fits your use case (personal / internal / open-source / closed-source commercial / app store / hardware), distribution region, and whether you need to keep modifications closed, or consult a qualified lawyer.

- **GPL-3.0-or-later obligations**: the repository is released as GPLv3-or-later; `src\` contains FFmpeg-derived parts and `dep\` contains GPL/LGPL/third-party components. If you distribute source, modified versions, or binaries (including statically linked into your program), GPLv3 generally requires providing complete corresponding source, retaining copyright/license notices, and marking changes; you cannot simply relicense this repository as MIT or closed-source proprietary. For closed-source distribution, first assess whether GPL copyleft is acceptable, or rewrite/replace the constrained parts.
- **Third-party licenses**: FFmpeg-derived (LGPL-2.1-or-later), Z-H264 (GPL-3.0-or-later), AGG 2.4, MIT, BSD-3-Clause, Apache-2.0, IJG, LGPL-3.0-or-later, etc.; see `THIRD_PARTY_NOTICES.md`. Keep `THIRD_PARTY_NOTICES.md`, `LICENSES\`, and source copyright headers when distributing; if you modify third-party files, preserve modification notices as required. Each component has different duties — review them item by item.
- **Not fully verified (honest disclosure)**: (1) the bundled default bitmap font resource (`dep\MemoryRaster_DefaultFont.RES`, etc.) was generated by an internal font-cache build pipeline, and the original font name/license is not recorded; (2) comments in `dep\Z.Cipher.imp_TSerpent.inc` say the S-box/data path follows Anderson/Biham/Knudsen's Serpent reference code, but no standalone license text is present (MARS/Twofish should also be re-checked). These two items are **not cleared**. Before commercial release, verify the font/reference-code licenses, replace them with clearly licensed self-made assets/independent implementations, or obtain legal advice. If your use case requires a fully provable chain of title, do not ship these files as-is.
- **HEVC patents**: H.265/HEVC is not royalty-free; no patent search/FTO was performed and no patent license is granted (patent pools such as Access Advance and Via LA, and independent owners, may hold patents). Before commercial distribution of an encoder/decoder (especially app-store, hardware, or paid products), perform a patent search or consult a patent lawyer; consider royalty-free alternatives if needed.
- **No warranty / liability**: provided “as is”, without express or implied warranty; see `LICENSE`. Compile and verify actual use cases, platforms, bitstream compatibility, and performance yourself; you bear the use and distribution risk.

**Quick self-check**: (1) Will you distribute source or binaries? → Prepare GPLv3 corresponding source and third-party notices first. (2) Do you need closed-source/static linking? → Confirm you can meet GPLv3/LGPL duties. (3) Is it commercial, app-store, or hardware distribution? → Assess HEVC patents and resolve the two “not fully verified” items above. (4) Not willing to accept any of these risks? → Do not use or distribute this repository until you have replaced or licensed the relevant parts.

---

## Algorithm, copyright, patent, and license notes

> This section is not legal advice. Consult a qualified lawyer for commercial use in your jurisdiction.

- **Copyright and license**: the original code in `src\` (other than the FFmpeg-derived files listed in the notices), `demo\`, `source-data\` and the project documentation was written by the author (Lao Zhang / PassByYou888) and is released under the **GNU General Public License v3.0 or later** in [`LICENSE`](LICENSE) (Copyright (C) 2026 Lao Zhang). `dep\` contains both author-written/adapted Z-framework code and third-party or upstream-derived components: FFmpeg CABAC tables and HEVC reference-derived logic (LGPL-2.1-or-later), shared Z-H264 units (GPL-3.0-or-later), AGG/AggPasMod, pascal_jls (MIT), CharLS (BSD-3-Clause), JsonDataObjects (MIT), mbed TLS Blowfish (Apache-2.0), IJG JPEG, libwebp (BSD-3-Clause), and FastMD5/MD5_Transform assembly (LGPL-3.0-or-later option). Copyrights remain with their respective owners; see [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md) and [`LICENSES/`](LICENSES/) for the complete inventory and license texts. `dep/Z.AES.pas` and `dep/Z.Int128.pas` were replaced on 2026-12-20 with independently written implementations and no longer contain code of uncertain provenance. x265 appears only as a compatibility/test reference name; no x265 source is included. GPLv3 requires providing corresponding source under GPLv3 and retaining third-party copyright/license notices when distributing (including binaries). A permissive release would require replacing the copied tables, reference-derived parts, and GPL/LGPL-constrained components; that strip was not done here.
- **Format and implementation**: this is the intra-IRAP subset of ITU-T H.265 / ISO/IEC 23008-2 (HEVC) and the Annex-B byte stream format. The standard text is copyrighted and not included; quantization tables, CABAC state tables, scan tables, transform matrices, etc. are normative values needed for interoperability. The x64 SIMD object files are generated from the included assembly sources for Win64 and shipped with the repository.
- **Algorithms**: CABAC arithmetic coding, inverse quantization and integer transforms, planar/DC/angular intra prediction, residual scanning, and in-loop deblocking are public mathematical and engineering methods. Copyright protects concrete code expression, not abstract algorithms or format ideas; jurisdictions differ.
- **Patents**: H.265 / HEVC is not royalty-free. Patent pools such as Access Advance and Via LA (HEVC / VVC pools) and other independent licensors manage many HEVC patents. Patents are territorial and time-limited, and improvement or continuation patents may remain in force. Commercial distribution of an HEVC encoder or decoder (especially hardware or app-store software) may require patent licenses in some countries. The author performed no patent search or FTO analysis and grants no patent license (GPLv3 covers copyright only). Search patents or consult a lawyer before commercial release; consider the author's other codec repositories for royalty-free alternatives.
- **Names and marks**: `Z-H265`, `H.265`, `HEVC`, `ITU-T H.265`, `ISO/IEC 23008-2`, `FFmpeg`, and `x265` are used only to describe format compatibility and origin; they do not imply endorsement, certification, or sponsorship by ITU-T, ISO/IEC, Access Advance, Via LA, FFmpeg, or x265.
- **No warranty**: provided "as is", without express or implied warranty; use at your own risk. See [`LICENSE`](LICENSE).

---

## License

**GPL-3.0-or-later** — free to use, copy, modify, and distribute; derivatives and binaries must remain GPLv3 with corresponding source and retained project and third-party copyright/license notices (see [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md) and [`LICENSES/`](LICENSES/)). Because the repository includes FFmpeg-derived parts, shared Z-H264 units, LGPL/MPL/Apache/BSD/MIT/IJG/AGG components and an embedded font resource, it cannot be re-released under a single permissive license such as MIT as-is; third-party licenses continue to apply to their respective components. Full text in [`LICENSE`](LICENSE).

---

## Dependencies and repository layout

- `src\` — H.265 codec (25 files): 16 `.pas`, 3 `.inc`, 3 Win64 COFF `.obj`, 3 GNU as `.s`.
- `dep\` — Dependency closure (305 files): 197 `.pas`, 105 `.inc`, 2 `.obj`, 1 `MemoryRaster_DefaultFont.RES`.
- `demo\` — Three Lazarus/FPC labs, `pmmake.pms`, and the `screenshots\` folder.
- `source-data\` — CodeBuilder config, PRU job spec, OX2 workspace/model.
- Root files — `README.md`, `README_en.md`, `llms.txt`, `LICENSE` (full GPL-3.0-or-later text and upstream attribution notes), `THIRD_PARTY_NOTICES.md` (third-party provenance, copyright and license list), `LICENSES/` (third-party license texts: LGPL/MIT/BSD/Apache/IJG/AGG), `.gitignore`.

**Why `dep\` is required**: the Reader / Writer in `src\` work directly with `TMRaster` and `TPlanarImage`, so they depend on the `Z.MemoryRaster` raster library for image access and scaling; the raster library in turn depends on `Z.Core`, `Z.PascalStrings`, `Z.UnicodeMixedLib`, `Z.MemoryStream`, `Z.Geometry2D/3D`, `Z.Status`, `Z.Agg`, and other Z-framework base units. `H265.Image_LIB` also reuses the shared `Z.h264.Common` colour conversion (which transitively references `Z.h264.Stats` / `Z.h264.Types`), so those 3 original `Z.h264.*` files stay in `dep\` unchanged instead of being duplicated. `dep\` is computed from real compile-time references (`uses` + `{$I}` + `{$L}` + `{$RESOURCE}`) and includes all `.inc` files, the MD5 object files, and the built-in font resource referenced by `{$RESOURCE}` in `Z.MemoryRaster.Font.inc`. See [`dep/README_en.md`](dep/README_en.md).

**Build paths**: add both `src\` and `dep\` to the unit search path (Lazarus `OtherUnitFiles` / command-line `-Fu`; Delphi Library Path or `-U`). Include directives such as `{$I ..\dep\Z.Define.inc}` and `{$I H265.Tables.Data.inc}` resolve relative to the source file, so no extra include search path is needed. `H265.Simd.pas` defines `H265_X64_ASM` and links the COFF objects only on `MSWINDOWS` + `CPUX64`; every other target compiles the pure-Pascal path automatically. Define `H265_NO_ASM` on the command line to force the pure-Pascal path for comparison.

**Core units**: `H265.Reader` / `H265.Writer` (elementary stream facade), `H265.Encoder` / `H265.Decoder` (encode/decode loops and worker pools), `H265.Params` (VPS/SPS/PPS and slice header), `H265.CABAC` + `H265.CabacDec.Data.inc` (CABAC engine and tables), `H265.Residual` (residual syntax), `H265.Transform` + `H265.Tables` + `H265.Tables.Data.inc` + `H265.Tables.Idct.inc` (integer transforms and tables), `H265.IntraPred` / `H265.InterPred` (intra/inter prediction), `H265.Deblock` (in-loop deblocking), `H265.Simd` (SIMD dispatch and pure-Pascal fallback), `H265.BitStream`, `H265.Types`, and `H265.Image_LIB`.

---

## Related projects: the Z audio/video technology family

The Z audio/video family consists of **audio/video application frameworks**, **basic video support libraries** and **basic audio support libraries**. The repositories have **no mandatory code dependency** on each other and each can be used standalone, yet they belong to one technical whole: the upper-layer application frameworks gather the codec libraries into a complete pure-Pascal media stack.

- **Audio/video application frameworks (upper layer, gathering the codec libraries)**
  - **[Z-MediaKit](https://github.com/PassByYou888/Z-MediaKit)** — pure-Pascal audio/video container, playback and streaming framework: natively muxes and demuxes MP4 / MKV / FLAC, drives the H.264 / H.265 video codecs and the MP3 / AAC / FLAC / Opus audio codecs (shipped in its `dep/` under their original `Z.*` names), and provides RTSP/RTMP push and pull plus an audio-master A/V-synchronised native player.
  - **[MiniAudioPortPascal](https://github.com/PassByYou888/MiniAudioPortPascal)** — application-level Pascal audio framework: gathers the four basic audio codec libraries (as `MA.MP3.*` / `MA.AAC.*` / `MA.FLAC.*` / `MA.Opus.*`) with the MiniAudio engine, playback/capture, mixing and spatial audio into one unified `MA.*` audio stack.
- **Basic video support libraries (video codecs, standalone repositories)**
  - **[Z-H264](https://github.com/PassByYou888/Z-H264)** — pure-Pascal H.264 Baseline codec library: Annex-B stream Reader/Writer facade, slice-parallel multithreaded encoder, multithreaded decoder, Win64 x64 SIMD, GPL-3.0-or-later.
  - **[Z-GIF](https://gitee.com/passbyyou888/Z-GIF)** — pure-Pascal GIF87a/GIF89a codec library: full LZW, exact/median-cut 256-colour quantisation, Floyd-Steinberg dithering, transparency, interlacing, delta-optimised animation, frame compositing, TMRaster facade, GPL-3.0-or-later.
  - **[Z-H265](https://github.com/PassByYou888/Z-H265)** — pure-Pascal H.265/HEVC intra-IRAP codec library: Annex-B stream Reader/Writer facade, 16x16-CTB intra encoder and decoder, slice-parallel multithreading and frame-batch decoding, Win64 x64 SIMD, GPL-3.0-or-later.
- **Basic audio support libraries (audio codecs, mutually independent)**
  - **[Z-MP3](https://github.com/PassByYou888/Z-MP3)** — standalone pure-Pascal MP3 codec library (MPEG-1 Layer III encoder + decoder with WAV / ID3 / Xing-LAME support).
  - **[Z-AAC](https://github.com/PassByYou888/Z-AAC)** — standalone pure-Pascal AAC-LC codec library (ADTS / M4A / WAV I/O).
  - **[Z-Flac](https://github.com/PassByYou888/Z-Flac)** — standalone pure-Pascal native FLAC codec library.
  - **[Z-Opus](https://github.com/PassByYou888/Z-Opus)** — standalone pure-Pascal Opus (CELT-only) and Ogg Opus codec library.
- **Build tool**: **[Z-PasMake / pmmake](https://github.com/PassByYou888/Z-PasMake)** — generates and builds the demo projects of these repositories.

**Where this repository fits**: this repository (Z-H265) is a **basic video support library** covering only H.265/HEVC intra-IRAP video coding and does not mandatorily depend on any other codec repository. [Z-MediaKit](https://github.com/PassByYou888/Z-MediaKit)'s `dep/` carries this repository's `Z.h265.*` units for container muxing, playback and streaming; the `Z.h264.Common` / `Stats` / `Types` files kept in this repository's `dep/` come from the fellow **basic video support library** [Z-H264](https://github.com/PassByYou888/Z-H264) and serve shared colour conversion only. The audio side is covered by the four **basic audio support libraries** ([Z-MP3](https://github.com/PassByYou888/Z-MP3), [Z-AAC](https://github.com/PassByYou888/Z-AAC), [Z-Flac](https://github.com/PassByYou888/Z-Flac), [Z-Opus](https://github.com/PassByYou888/Z-Opus)) and the audio application framework [MiniAudioPortPascal](https://github.com/PassByYou888/MiniAudioPortPascal); they meet this library inside Z-MediaKit.

---

## Technology Systems

Classified by source files:

- H.265 / HEVC Video Codec (S14)
- Rendering & Graphics (S09)
- Core Library (S01)

---

## Code Statistics

- Code lines (non-empty, non-comment): 228,447
- Physical lines: 294,744
- Code files: 331
- Language breakdown: Pascal 227,113 (99.4%); ASM 1,334 (0.6%)
- Counting rules: code lines are non-empty, non-comment lines; binaries and form/project descriptor files are excluded.

---

## Hypothetical AI Regeneration Cost Estimate

> Note: This repository was not necessarily written entirely by AI; much of the code may be human-written. The figures below are only a hypothetical budget for regenerating the entire codebase with AI from scratch, not actual expenses. Based on December 2026 API list prices (1 USD ≈ 7.1 CNY), assuming daytime work (no DeepSeek off-peak discount) and, based on statistical estimates, an average of 3 or more failed attempts per project; here we conservatively assume 3 failures (1 success + 3 failed retries = 4 attempts in total), with 5x source tokens for input and 2x for output per attempt, excluding caching and Batch discounts.
>
> No project is conjured out of thin air: every project is built through repeated failures, setbacks, and retries, which is the normal way an AI agent develops software. Before agents and the AI era became mainstream, the author also frequently overturned his own designs and architectures; each overturn was a step forward, and each overturn meant starting over from scratch. Traces of this evolution can be seen in projects such as ZServer4D and in the path from ZNet to ZNetV2.

- Source size: about 2,747,202 tokens (estimated at 3.34 characters/token)
- Estimated token consumption: about 54,944,040 input tokens, about 21,977,616 output tokens
- DeepSeek (deepseek-v4-pro daytime): about ¥1,088 ($153)
- Claude (Claude Sonnet 5.5/5.6): about ¥2,341 ($330)
- GPT (GPT-6.2 Sol): about ¥2,341 ($330)

---

## All demo screenshots

These screenshots come from `-auto` self-test runs of the three Lazarus / FPC labs and were converted to quality-50 JPG with the bundled MemoryRaster raster library; files live in `demo\screenshots\`.

**_001_H265_ReaderWriterLab**: reader/writer workbench — record, play, and open `.h265` elementary streams, step through frames (each frame is an independent IDR), toggle Fit scaling; includes 55 built-in self-test checks.

![](demo/screenshots/_001_H265_ReaderWriterLab.jpg)

**_002_H265_EncoderLab**: encoder parameter lab — tune size, frame rate, frame count, QP, loop filter, chroma offsets, key-picture NAL type, and multithreading, then decode and verify PSNR; includes 153 built-in self-test checks.

![](demo/screenshots/_002_H265_EncoderLab.jpg)

**_003_H265_DecoderLab**: decoder parameter lab — frame-by-frame decode and seek, decoder deblock switch and offsets, scaling and copy mode, and multithreaded/batch decoding switches; includes 25 built-in self-test checks.

![](demo/screenshots/_003_H265_DecoderLab.jpg)

---

## About the author

**Lao Zhang (QQ: 600585)**

This repository packages the pure-Pascal H.265/HEVC IRAP codec accumulated in the Z framework — reader/writer facade, multithreaded encoder/decoder, and three labs — as a self-contained repository that keeps the Z-framework base and raster-library dependencies instead of stripping them, so it builds, runs, and toggles parameters right after cloning.

Issues, PRs, and direct integration are welcome. Compile and verify your actual use case before adopting it; respect GPLv3 and local law where HEVC patents and upstream table provenance are involved.

**2026**, maintained.
