# Radix-Max0Performance — `Legv7Max` Partial Dual-Issue Multi-Core Application SoC

> **Project**: `Leg RISC Open Source Project` · **Release**: `Leg2026-11` · **License**: `Apache-2.0`  
> **Technical Reference Manual**: [**English**](./docs/RADIX_MAX0_PERFORMANCE_TECHNICAL_REFERENCE_MANUAL.en.md) · [**简体中文**](./docs/RADIX_MAX0_PERFORMANCE_TECHNICAL_REFERENCE_MANUAL.md) · [**日本語**](./docs/RADIX_MAX0_PERFORMANCE_TECHNICAL_REFERENCE_MANUAL.ja.md)

`Radix-Max0Performance` is the **`Legv7Max` high-efficiency performance upgrade** of `Radix-Max0`, combining an in-order energy-efficient pipeline with a **96-bit cross-boundary fetch + asymmetric dual decode + partial dual-issue** microarchitecture:

- **Full `Legv7Max` ISA**: Seamless `A32` + `T16`/`T32` interworking, hardware `SDIV`/`UDIV`, single-cycle `MOVW`/`MOVT` fusion, `IT` blocks, bitfields (`BFI`/`UBFX`/`SBFX`), `LDREX`/`STREX`, 2-level `VMSAv7` MMU (`TTBR0`/`TTBR1`/`TTBCR`/`ASID`), and 32-register `VFPv3-D16`.
- **Asymmetric partial dual-issue**: Full-feature primary slot + fast secondary slot (`ALU`/`MOVT`/bitfield/branch folding/single-word load-store/register `VFP`) with primary full ALU + lightweight secondary ALU (**`1.560 IPC`** single-core hot kernel).
- **QEMU Cortex-A7 lockstep**: 26/26 suites covering A32/T32/MMU+COW/VFPv3 (**`99.9874%`** bit-level match, `23/26` at `100.000%`, `1,499` observed partial dual-issues).
- **Coherent SMP cluster (`NUM_CORES = 2` default, supports `1..4`)**: `tb/tb_radix_max0_perf_dual.sv` passes (`0xA702CAFE`, `2,791` dual-issues, `LegSCU` write snooping + `LegDIC` `SGI`/`PPI #29` + 4 KB `COW` + `VFPv3`).
