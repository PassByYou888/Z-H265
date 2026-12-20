# demo — three H.265 labs

> Chinese version: [README.md](README.md) | English version: [README_en.md](README_en.md)

This directory contains three Lazarus / FPC (LCL) labs for verifying and demonstrating the pure-Pascal H.265/HEVC IRAP codec in `src\` + `dep\`. The UI and logs are in English and body controls are at least 12pt; any `.h265` input or recorded output is placed next to the executable with the executable name as the prefix.

| Demo | Purpose | `-auto` self-test | Screenshot |
|---|---|---|---|
| `_001_H265_ReaderWriterLab` | Reader/writer workbench: `Record 120 frames` encodes a synthetic 320x240@30 qp26 clip (every picture is an independent IDR access unit with VPS/SPS/PPS); `Play` / `Pause`; `Open...` opens any Annex-B `.h265`; `Prev frame` / `Next frame` step frame by frame; `Fit: ON/OFF` toggles Fit scaling; `Self test` runs built-in checks | 55 PASS / 0 FAIL | [`screenshots/_001_H265_ReaderWriterLab.jpg`](screenshots/_001_H265_ReaderWriterLab.jpg) |
| `_002_H265_EncoderLab` | Encoder parameter lab: edit Width / Height / FPS / Frames / Slice QP, PPS init_qp_minus26, Cb/Cr QP offsets, Deblock beta/tc div2, Key NAL type (19/20/21), Loop filter, Threads / Multithread / Auto threads on the left; `MemoDocs` explains meaning, range, defaults, and how to change each value; `Encode clip` writes `<exe>_encoded.h265`, `Decode + verify` reads it back with the Reader and computes PSNR, `Defaults` restores defaults, `Self test` runs built-in checks | 153 PASS / 0 FAIL | [`screenshots/_002_H265_EncoderLab.jpg`](screenshots/_002_H265_EncoderLab.jpg) |
| `_003_H265_DecoderLab` | Decoder parameter lab: `Generate sample` writes a sample `.h265`; `Decode frame` / `Next frame` / `Prev frame` step frame by frame; adjust Fit scaling, seek frame index, decoder loop filter and beta/tc overrides, `Copy pixels` copy/zero-copy mode, and multithreaded batch decode with thread count; `Self test` runs built-in checks | 25 PASS / 0 FAIL | [`screenshots/_003_H265_DecoderLab.jpg`](screenshots/_003_H265_DecoderLab.jpg) |

## Build and run

Project files are generated/corrected by `pmmake` (<https://github.com/PassByYou888/Z-PasMake>) from `demo\pmmake.pms` using relative paths only: `OtherUnitFiles = "..;..\..\src;..\..\dep"`, executables in `demo\Binary\`, intermediates in `demo\Temp\` (ignored by the root `.gitignore`). The three generated `.lpi` files are committed; re-running `pmmake` is idempotent.

```bat
pmmake demo\pmmake.pms --dry-run
pmmake demo\pmmake.pms --build --mode=Release
lazbuild demo\_001_H265_ReaderWriterLab\_001_H265_ReaderWriterLab.lpi
demo\Binary\_001_H265_ReaderWriterLab.exe -auto
```

`-auto` (or `--auto`) runs the complete built-in self-test unattended, writes `<exe>_run.log`, captures `<exe>_screen.png`, closes the form, and exits with the test result (0 = pass). The log ends with `self test end: N passed, 0 failed` (`_001` prints `UI smoke end: 55 passed, 0 failed (total)`, `_002` prints `self test end: 153 passed, 0 failed`, and `_003` prints `self test end: 25 passed, 0 failed`). Each executable can be copied alone to an empty directory and still runs with all outputs beside it.

## Screenshots

The three quality-50 JPG screenshots live in `demo\screenshots\` and are embedded with captions at the end of the root `README.md` / `README_en.md`; this file only links to them and does not duplicate the images.

## Notes

- The three labs are LCL projects and build only with Lazarus / FPC, not Delphi VCL.
- The codec library itself (`src\` + `dep\`) consists of plain Pascal units usable directly from Delphi projects; see the root README and `dep\README_en.md`.
- `pmmake.pms` keeps `kinds = both`, so any future `.dpr` project gets a matching `.dproj` automatically.