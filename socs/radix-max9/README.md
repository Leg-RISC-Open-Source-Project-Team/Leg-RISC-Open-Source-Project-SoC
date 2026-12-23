# `Radix-Max9` — Clean-Room `Legv7Max` Out-of-Order Application Processor & Zynq Linux SoC

**English** · [**English TRM**](./docs/RADIX_MAX9_TECHNICAL_REFERENCE_MANUAL.en.md) · [**简体中文 TRM**](./docs/RADIX_MAX9_TECHNICAL_REFERENCE_MANUAL.md) · [**日本語 TRM**](./docs/RADIX_MAX9_TECHNICAL_REFERENCE_MANUAL.ja.md)

[![Core](https://img.shields.io/badge/Core-Radix--Max9_(2--Wide_OoO)-0F172A)](https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-IP/blob/main/cores/radix-max9/rtl/radix_max9_core.sv)
[![Release](https://img.shields.io/badge/Release-Leg2026--27-2563EB)](https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-IP/blob/main/CHANGELOG.md)
[![Profile](https://img.shields.io/badge/ISA-Legv7Max_(VMSAv7_MMU_%2B_VFPv3--D16)-16A34A)](https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-ISA)
[![Linux VMM](https://img.shields.io/badge/Linux_VMM_%26_Mizar_Z7_Silicon-PASSED_(1.918_IPC)-059669)](#quick-simulation)
[![License](https://img.shields.io/badge/License-Apache--2.0-7C3AED)](../../LICENSE)

---

## Overview

**`Radix-Max9`** is the flagship **32-bit out-of-order superscalar application processor** in the **Leg RISC Open Source Project**, paired with a **Zynq-7020 `S_AXI_HP0` (64 MB DDR3) Linux-Ready SoC subsystem** (VMM/MMU behavior tests; no full mainline kernel boot yet):

- **Out-of-Order Superscalar Core**: Dual-word fetch + branch prediction + dual `A32`/`T32` decode + multi-domain Tomasulo register renaming (`RAT`, `VRAT`, `FRAT`) + in-order Smith-Pleszkun ROB + concurrent execution pipelines (original 8-entry ROB measured **`1.918 IPC`** on Mizar Z7 silicon via JTAG; current IP core expanded to 16/32/64 ROB with full IEEE-754 `VFPv3-D16`).
- **Full `VMSAv7` Virtual Memory & `VFPv3-D16`**: 1 MB Section and 4 KB Small Page 2-level hardware page-table walker (PTW), `TTBR0`/`TTBR1` (`TTBCR.N`) split, 8-bit `ASID` (`CONTEXTIDR`), `TPIDR*` TLS registers, copy-on-write (`COW`) precise re-execution, and `FPEXC.EN` lazy FPU context switching.
- **Dual RTL Delivery**:
  - [`rtl/`](./rtl/): Zero-wait tightly-coupled bare-metal SoC (`51,549` Slice LUTs on single `xc7z020-2` FPGA, JTAG `0xA909CAFE`).
  - [`linux_soc/`](./linux_soc/): Multi-cycle bus handshake, 64-bit AXI3 `M_AXI_HP0` DDR3 master, 16550A `ttyS0` UART, 64-bit `clocksource`/`clockevents` timer, interrupt controller, and device tree (`0x4C4E5839 "LNX9"` kernel VMM + user-mode `/init` testbench passed).

---

## Directory Layout

| Path | Description |
| :--- | :--- |
| [`docs/RADIX_MAX9_TECHNICAL_REFERENCE_MANUAL.en.md`](./docs/RADIX_MAX9_TECHNICAL_REFERENCE_MANUAL.en.md) | **Radix-Max9 Technical Reference Manual & Linux SoC Integration Guide** (EN / ZH / JA) |
| [`rtl/radix_max9_core.sv`](https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-IP/blob/main/cores/radix-max9/rtl/radix_max9_core.sv) · [`rtl/max9_core.sv`](https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-IP/blob/main/cores/radix-max9/rtl/max9_core.sv) | `Radix-Max9` out-of-order core RTL (vendor-neutral SystemVerilog-2012) |
| [`common/legv7/leg_vfp_fpu.sv`](https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-IP/blob/main/common/legv7/leg_vfp_fpu.sv) | Shared 16×64-bit IEEE-754 `VFPv3-D16` (FP32/FP64) floating-point unit |
| [`rtl/max9_soc.sv`](./rtl/max9_soc.sv) · [`tb/tb_max9.sv`](./tb/tb_max9.sv) | Zero-wait bare-metal 2-level MMU + `VFPv3` + superscalar IPC testbench (`0xA909CAFE`, `1.918 IPC`) |
| [`linux_soc/`](./linux_soc/) | **Zynq `S_AXI_HP0` 64 MB DDR3 Linux SoC** ([`max9_zynq_linux_soc.sv`](./linux_soc/rtl/max9_zynq_linux_soc.sv), [`legv7_max9_zynq.dts`](./linux_soc/dts/legv7_max9_zynq.dts), Vivado BD scripts, [`tb_max9_zynq_linux.sv`](./linux_soc/tb/tb_max9_zynq_linux.sv)) |
| [`leg_radix_max9.core`](./leg_radix_max9.core) · [`RELEASE_MANIFEST.json`](./RELEASE_MANIFEST.json) | FuseSoC `CAPI=2` manifest and verification provenance |

---

## Quick Simulation

```bash
# 1. Bare-metal 2-wide OoO + 2-level MMU + VFPv3 benchmark (expects 0xA909CAFE, Kernel IPC = 1.918)
xvlog --sv -f tb/filelist.f && xelab tb_max9 -s sim_max9 && xsim sim_max9 -R -onfinish quit

# 2. Zynq S_AXI_HP0 DDR3 Linux VMM + MODE_USR /init + COW + lazy VFP simulation (expects 0x4C4E5839 'LNX9')
cd linux_soc && xvlog --sv -f tb/filelist_linux.f && xelab tb_max9_zynq_linux -s sim_linux && xsim sim_linux -R -onfinish quit
```
