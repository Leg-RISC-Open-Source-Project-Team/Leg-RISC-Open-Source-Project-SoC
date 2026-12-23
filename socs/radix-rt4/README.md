# `Radix-RT4` — Clean-Room `Legv7Realtime` 2-Wide Superscalar Hard Real-Time SoC

**English** · [**English TRM**](./docs/RADIX_RT4_TECHNICAL_REFERENCE_MANUAL.en.md) · [**简体中文 TRM**](./docs/RADIX_RT4_TECHNICAL_REFERENCE_MANUAL.md) · [**日本語 TRM**](./docs/RADIX_RT4_TECHNICAL_REFERENCE_MANUAL.ja.md)

[![Core](https://img.shields.io/badge/Core-Radix--RT4-0F172A)](https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-IP/blob/main/cores/radix-rt4/rtl/radix_rt4_core.sv)
[![Release](https://img.shields.io/badge/Release-Leg2026--8-2563EB)](https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-IP/blob/main/CHANGELOG.md)
[![Profile](https://img.shields.io/badge/ISA-Legv7Realtime_(A32%2FT32_Interworking)-16A34A)](https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-ISA)
[![CoreMark](https://img.shields.io/badge/CoreMark-3.92_CM%2FMHz_(A32)_%7C_3.74_CM%2FMHz_(T32)-059669)](#quick-simulation)
[![License](https://img.shields.io/badge/License-Apache--2.0-7C3AED)](../../LICENSE)

---

## Overview

**`Radix-RT4`** is the **32-bit in-order 2-wide superscalar hard real-time processor** in the **Leg Radix** family, targeting deterministic industrial control, flight/automotive control, baseband, and storage controllers:

- **Seamless `A32` + `T16`/`T32` Interworking**: Dynamic `CPSR.T` switching via `BX`/`BLX`, `POP {..., pc}`, `LDR pc`, and `SRS`/`RFE`, plus hardware `SDIV`/`UDIV`, saturating DSP (`QADD`/`QSUB`/`QDADD`/`QDSUB`), and halfword/long MAC (`SMULxy`/`SMLAxy`/`SMLAL`).
- **2-Wide In-Order Superscalar Pipeline**: Single-cycle 64-bit `ITCM` dual-word fetch + parallel dual decode + zero-wait `DTCM` with 4-byte-lane store-to-load forwarding (`ALU+ALU`, `DTCM Load+ALU`, `ALU+Branch`; **`2.000 IPC`** peak, **`1.602 IPC`** on-board kernel, **`3.9183 CoreMark/MHz` (A32) / `3.7447 CoreMark/MHz` (T32)**).
- **Hard Real-Time Exceptions & 8-Region `PMSAv7` MPU**: 7-mode banked register file with private `FIQ` `R8_fiq–R14_fiq` (`10,511` FIQ samples: **`1–10` cycles latency, `2.43` avg**) + CP15 8-region MPU (higher-region priority override, 8-subregion `SRD`, `XN` Prefetch Abort `IFSR`/`IFAR`, precise Data Abort `DFSR`/`DFAR`).

---

## Directory Layout

| Path | Description |
| :--- | :--- |
| [`docs/RADIX_RT4_TECHNICAL_REFERENCE_MANUAL.en.md`](./docs/RADIX_RT4_TECHNICAL_REFERENCE_MANUAL.en.md) | **Radix-RT4 Technical Reference Manual & Integration Guide** (EN / ZH / JA) |
| [`rtl/radix_rt4_core.sv`](https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-IP/blob/main/cores/radix-rt4/rtl/radix_rt4_core.sv) · [`rtl/rt4_core.sv`](https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-IP/blob/main/cores/radix-rt4/rtl/rt4_core.sv) | `Radix-RT4` core RTL (vendor-neutral SystemVerilog-2012) |
| [`rtl/legv7_a32_decoder.sv`](https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-IP/blob/main/cores/radix-rt4/rtl/legv7_a32_decoder.sv) · [`rtl/legv7_t32_decoder.sv`](https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-IP/blob/main/cores/radix-rt4/rtl/legv7_t32_decoder.sv) | Parallel `A32` / `T16`+`T32` clean-room decoders with `PATENT_EPOCH` gating |
| [`rtl/rt4_soc.sv`](./rtl/rt4_soc.sv) | Vendor-neutral single-cycle `ITCM`/`DTCM` reference SoC & hardware IPC window |
| [`tb/tb_rt4.sv`](./tb/tb_rt4.sv) · [`tb/tb_rt4_accept.sv`](./tb/tb_rt4_accept.sv) | Bare-metal superscalar + MPU self-check (`0xA704CAFE`) & 4-gate real-time acceptance testbench |
| [`sw/baremetal/`](./sw/baremetal/) · [`sw/acceptance_gates/`](./sw/acceptance_gates/) | Bare-metal assembly & Gate 1 (7-mode nested FIQ), Gate 2 (8-region MPU), Gate 4 (FIQ WCET) sources |
| [`leg_radix_rt4.core`](./leg_radix_rt4.core) · [`RELEASE_MANIFEST.json`](./RELEASE_MANIFEST.json) | FuseSoC `CAPI=2` manifest and 4-gate acceptance provenance |

---

## Quick Simulation

```bash
# Run Radix-RT4 dual-issue + FIQ + 8-region MPU self-check (expects 0xA704CAFE, Kernel IPC = 1.602)
xvlog --sv -f tb/filelist.f && xelab tb_rt4 -s sim_rt4 && xsim sim_rt4 -R -onfinish quit
```
