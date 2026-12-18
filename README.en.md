<div align="center">

<img src="./assets/leg-risc-logo.jpg" width="180" alt="Leg RISC Logo" />

# Leg RISC — SoC and system verification

Integrated Radix systems with heterogeneous SMP and AMP, MCU, Linux and FPGA examples.

[简体中文](./README.md) · **English** · [日本語](./README.ja.md) · [Org Home](https://github.com/Leg-RISC-Open-Source-Project-Team) · [ISA Repo](https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-ISA) · [IP](https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-IP)

[![CI](https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-SoC/actions/workflows/ci.yml/badge.svg)](https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-SoC/actions/workflows/ci.yml)

</div>

### Quick Start

```bash
git clone https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-SoC.git
cd Leg-RISC-Open-Source-Project-SoC
python prepare.py
python cores/leg-soc-biglittle/run_smp.py 11 24 26
```

Setup fetches a pinned IP revision and verifies its files. For local sources run `python prepare.py ../Leg-RISC-Open-Source-Project-IP`.

## Systems

| Platform | Components | Verification |
|---|---|---|
| [big.LITTLE](cores/leg-soc-biglittle/) | Max9 + Max0Performance | [XSIM 1+1 · 2+1 · 2+2 · 2+4 · 2+6](cores/leg-soc-biglittle/SIMULATION.md) |
| [**Leg-SoC-RT4-E3**](./cores/leg-soc-rt4-e3/) | RT4 + Embedded3 | 32 CRC · 5 cycles to FIQ |
| MCU | [Embedded0](cores/radix-embedded0/) · [0Plus](cores/radix-embedded0plus/) · [3](cores/radix-embedded3/) | FreeRTOS |
| SMP | [Max0](cores/radix-max0/) · [Max0Performance](cores/radix-max0-performance/) · [LegFabric-MC](cores/leg-fabric-mc/) | LDREX / STREX |
| Linux | [Max9](cores/radix-max9/linux_soc/) | Zynq-7020 |
| RT | [RT4](cores/radix-rt4/) | CoreMark |

The SMP suite requires Vivado XSIM and Arm GNU tools. Run `make sim-smp` for all nine cases.

[IP revision](IP_REVISION) · [Apache-2.0](LICENSE) · [Policy](PATENT_AND_TRADEMARK_POLICY.md)
