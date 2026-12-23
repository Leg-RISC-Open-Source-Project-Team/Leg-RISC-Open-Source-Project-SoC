# `Radix-Embedded3` — Clean-Room `Legv7Embedded` 32-bit Microcontroller SoC

**English** · [**English TRM**](./docs/RADIX_EMBEDDED3_TECHNICAL_REFERENCE_MANUAL.en.md) · [**简体中文 TRM**](./docs/RADIX_EMBEDDED3_TECHNICAL_REFERENCE_MANUAL.md) · [**日本語 TRM**](./docs/RADIX_EMBEDDED3_TECHNICAL_REFERENCE_MANUAL.ja.md)

[![Core](https://img.shields.io/badge/Core-Radix--Embedded3-0F172A)](https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-IP/blob/main/cores/radix-embedded3/rtl/embedded3_core.sv)
[![Release](https://img.shields.io/badge/Release-Leg2026--8-2563EB)](https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-IP/blob/main/CHANGELOG.md)
[![Profile](https://img.shields.io/badge/ISA-Legv7Embedded_(T16%2FT32)-16A34A)](https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-ISA)
[![FreeRTOS](https://img.shields.io/badge/FreeRTOS_V11.1.0-Silicon_Verified_(8.89M_Cycles)-059669)](#quick-simulation--fpga-reproduction)
[![License](https://img.shields.io/badge/License-Apache--2.0-7C3AED)](../../LICENSE)

---

## Overview

**`Radix-Embedded3`** is the first 32-bit microcontroller core in the **Leg RISC Open Source Project** to complete **QEMU 11.1.0 instruction-by-instruction lockstep + Mizar Z7 (`xc7z020-2`) FPGA JTAG sign-off + unmodified mainline FreeRTOS V11.1.0 (`GCC/ARM_CM3/port.c`) 8.89M-cycle on-board soak testing**:

- **ISA (`Legv7Embedded`)**: Mixed 16/32-bit `T16`/`T32` encoding with `IT` conditional blocks, single-cycle `MUL`/`UMULL`/`SMULL`, hardware `SDIV`/`UDIV`, bitfield ops (`BFI`/`UBFX`/`CLZ`/`RBIT`/`REV*`), `LDRD`/`STRD`, `TBB`/`TBH`, and `LDREX`/`STREX`.
- **Microarchitecture**: 3-stage Harvard in-order pipeline + combinational zero-wait `LDR` + 4-byte-lane store-to-load forwarding (**`1.000 IPC`** theoretical peak, **`0.879 IPC`** bare-metal kernel, **`0.724 IPC`** sustained FreeRTOS).
- **Exceptions & Interrupts**: Dual stack pointers (`MSP`/`PSP`) + clean-room **`LegVIC`** (24-bit `SysTick`, `PendSV`, `SVCall`, 8 external IRQs, **4-bit `0xF0` dynamic priority arbitration**, `BASEPRI`/`BASEPRI_MAX`/`PRIMASK`/`FAULTMASK`, `CCR.STKALIGN=1`).

---

## Directory Layout

| Path | Description |
| :--- | :--- |
| [`docs/RADIX_EMBEDDED3_TECHNICAL_REFERENCE_MANUAL.en.md`](./docs/RADIX_EMBEDDED3_TECHNICAL_REFERENCE_MANUAL.en.md) | **Radix-Embedded3 Technical Reference Manual & Integration Guide** (EN / ZH / JA) |
| [`rtl/embedded3_core.sv`](https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-IP/blob/main/cores/radix-embedded3/rtl/embedded3_core.sv) | `Radix-Embedded3` processor core top (vendor-neutral SystemVerilog-2012) |
| [`rtl/legv7_t32_decoder.sv`](https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-IP/blob/main/cores/radix-embedded3/rtl/legv7_t32_decoder.sv) | Clean-room `T16`/`T32` decoder with static `PATENT_EPOCH` gating |
| [`rtl/legv7_alu_shifter.sv`](https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-IP/blob/main/cores/radix-embedded3/rtl/legv7_alu_shifter.sv) | Barrel shifter, flag ALU, 32/64-bit multiplier, and hardware `SDIV`/`UDIV` |
| [`rtl/embedded3_mcu_soc.sv`](./rtl/embedded3_mcu_soc.sv) | **FreeRTOS reference MCU SoC** (16 KB banked ROM + 16 KB zero-wait SRAM + `TMR0`/`TMR1` + 32-word mailbox) |
| [`rtl/embedded3_soc.sv`](./rtl/embedded3_soc.sv) | Minimal bare-metal benchmark & cycle-accurate IPC measurement SoC |
| [`tb/tb_embedded3.sv`](./tb/tb_embedded3.sv) · [`tb/tb_emb3_freertos.sv`](./tb/tb_emb3_freertos.sv) | Bare-metal self-check (`0xE303CAFE`) & unmodified FreeRTOS V11.1.0 3-task + 3-level nested IRQ testbench (`0x50415353`, `checks=0x3FFF`) |
| [`sw/baremetal/`](./sw/baremetal/) · [`sw/freertos_demo/`](./sw/freertos_demo/) | Bare-metal assembly, FreeRTOS 3-task preemption sources, linker scripts, and prebuilt `.hex` images |
| [`fpga/mizar_z7/`](./fpga/mizar_z7/) | Mizar Z7 (`xc7z020clg400-2`) FPGA wrapper, JTAG `BSCANE2` bridge, XDC constraints, and Tcl build/readback scripts |
| [`leg_radix_embedded3.core`](./leg_radix_embedded3.core) · [`RELEASE_MANIFEST.json`](./RELEASE_MANIFEST.json) | FuseSoC `CAPI=2` manifest and release provenance |

---

## Quick Simulation & FPGA Reproduction

```bash
# 1. Bare-metal ISA + patent-gating + IPC self-check (Vivado XSIM)
xvlog --sv -f tb/filelist.f && xelab tb_embedded3 -s sim_bare && xsim sim_bare -R -onfinish quit

# 2. Unmodified FreeRTOS V11.1.0 3-task preemption + nested IRQ closed-loop simulation
xvlog --sv -f tb/filelist_freertos.f && xelab tb_emb3_freertos -s sim_frtos && xsim sim_frtos -R -onfinish quit

# 3. Build Mizar Z7 (xc7z020-2) FreeRTOS bitstream and read live JTAG telemetry
vivado -mode batch -source fpga/mizar_z7/build_mizar_z7_freertos.tcl
xsdb fpga/mizar_z7/verify_mizar_z7_jtag.tcl
```
