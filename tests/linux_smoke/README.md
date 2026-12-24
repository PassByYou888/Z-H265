# Linux 控制台冒烟测试（smoke_h265_linux）

用途：在 Linux x86_64 上验证 `src/` + `dep/` 能脱离 Windows 单元编译，并完成一次真实编码→解码回环。

## 构建与运行

在仓库根目录执行（FPC 3.2.2）：

    mkdir -p build/units build/bin
    fpc -Mdelphi -O1 -Fusrc -Fudep -FUbuild/units -FEbuild/bin tests/linux_smoke/smoke_h265_linux.pas
    ./build/bin/smoke_h265_linux

## 覆盖内容

- 编码：128×128、4 帧、QP 26、每帧 IDR；`TH265Encoder` 三种线程模式（单 slice、固定 4 slice、AutoThreads）。
- 解码：`TH265Decoder.Decode` 逐帧解回并检查尺寸，统计亮度平面平均绝对误差（阈值 < 40）。
- 同时覆盖 Linux 下的单调计时（`clock_gettime(CLOCK_MONOTONIC)` 纳秒，`FDbgFreq = 1e9`）与 `/proc/cpuinfo` CPU 拓扑读取（自动线程）。

## 最近一次实测（2026-12-24）

- 环境：Ubuntu 22.04.5 LTS x86_64，FPC 3.2.2，控制台环境。
- 结果：`H265 LINUX ROUNDTRIP PASS`，exit 0。
  - single：threads=1，4 帧 128×128，mean|dY|=1.25
  - fixed4：threads=4 workers=3，mean|dY|=1.22
  - auto：threads=2 workers=1，mean|dY|=1.24
- 未在 Linux 构建 LCL GUI demo；Win64 `.obj`/汇编 SIMD 内核在非 Windows 目标不参与编译，自动退回纯 Pascal 路径。