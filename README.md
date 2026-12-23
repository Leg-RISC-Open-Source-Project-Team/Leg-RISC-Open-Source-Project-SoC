<div align="center">

<img src="./assets/leg_risc_horizontal.svg" width="420" alt="Leg RISC Logo" />

# Leg RISC — SoC and system verification

Integrated Radix systems with LegFabric-MC / LegSCU interconnects, heterogeneous SMP/AMP, MCU, Linux and FPGA examples.

**English** · [简体中文](./README.zh.md) · [日本語](./README.ja.md) · [Org Home](https://github.com/Leg-RISC-Open-Source-Project-Team) · [ISA Repo](https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-ISA) · [IP](https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-IP)

[![CI](https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-SoC/actions/workflows/ci.yml/badge.svg)](https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-SoC/actions/workflows/ci.yml)

</div>

### Quick Start

```bash
git clone https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-SoC.git
cd Leg-RISC-Open-Source-Project-SoC
python prepare.py
python socs/leg-soc-ultranano/run_smp.py 11 24 26
```

Setup fetches a pinned IP revision and verifies its files. For local sources run `python prepare.py ../Leg-RISC-Open-Source-Project-IP`.

> LegSLC and its SRAM have standalone simulation coverage only. No CPU or SoC integrates them yet. CPU cores do not yet use common/prim/.

## Systems

| Platform | Components | Verification |
|---|---|---|
| [ultra.NANO](socs/leg-soc-ultranano/) | Max9 + Max0Performance | [XSIM 1+1 · 2+1 · 2+2 · 2+4 · 2+6](socs/leg-soc-ultranano/SIMULATION.md) |
| [**Leg-SoC-RT4-E3**](./socs/leg-soc-rt4-e3/) | RT4 + Embedded3 | 32 CRC · 5 cycles to FIQ |
| MCU | [Embedded0](socs/radix-embedded0/) · [0Plus](socs/radix-embedded0plus/) · [3](socs/radix-embedded3/) | FreeRTOS |
| SMP | [Max0](socs/radix-max0/) · [Max0Performance](socs/radix-max0-performance/) · [LegFabric-MC](socs/leg-fabric-mc/) | LDREX / STREX |
| Linux-Ready VMM/MMU behavior tests (no full kernel boot) | [Max9](socs/radix-max9/linux_soc/) | Zynq-7020 |
| RT | [RT4](socs/radix-rt4/) | CoreMark |

The SMP suite requires Vivado XSIM and Arm GNU tools. Run `make sim-smp` for all nine cases.

[IP revision](IP_REVISION) · [Apache-2.0](LICENSE) · [Policy](PATENT_AND_TRADEMARK_POLICY.md)

---

People own architecture decisions, patent review and sign-off. AI assists with RTL, test vectors and documentation in three languages. Results rely on QEMU lockstep, Verilator / XSIM simulations, synthesis or board reports.
