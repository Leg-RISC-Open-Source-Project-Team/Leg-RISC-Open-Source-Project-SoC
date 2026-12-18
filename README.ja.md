<div align="center">

<img src="./assets/leg-risc-logo.jpg" width="180" alt="Leg RISC Logo" />

# Leg RISC — SoC とシステム検証

Radix を使った異種 SMP・AMP、MCU、Linux、FPGA の実装例。

[简体中文](./README.md) · [English](./README.en.md) · **日本語** · [組織ホーム](https://github.com/Leg-RISC-Open-Source-Project-Team) · [ISA リポジトリ](https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-ISA) · [IP](https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-IP)

[![CI](https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-SoC/actions/workflows/ci.yml/badge.svg)](https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-SoC/actions/workflows/ci.yml)

</div>

### Quick Start

```bash
git clone https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-SoC.git
cd Leg-RISC-Open-Source-Project-SoC
python prepare.py
python cores/leg-soc-biglittle/run_smp.py 11 24 26
```

初回は指定の IP を取得して検証します。ローカル版は `python prepare.py ../Leg-RISC-Open-Source-Project-IP` で指定できます。

## システム一覧

| 構成 | コア | 検証 |
|---|---|---|
| [big.LITTLE](cores/leg-soc-biglittle/) | Max9 + Max0Performance | [XSIM 1+1 · 2+1 · 2+2 · 2+4 · 2+6](cores/leg-soc-biglittle/SIMULATION.md) |
| [**Leg-SoC-RT4-E3**](./cores/leg-soc-rt4-e3/) | RT4 + Embedded3 | 32 CRC · 5 サイクル FIQ |
| MCU | [Embedded0](cores/radix-embedded0/) · [0Plus](cores/radix-embedded0plus/) · [3](cores/radix-embedded3/) | FreeRTOS |
| SMP | [Max0](cores/radix-max0/) · [Max0Performance](cores/radix-max0-performance/) · [LegFabric-MC](cores/leg-fabric-mc/) | LDREX / STREX |
| Linux | [Max9](cores/radix-max9/linux_soc/) | Zynq-7020 |
| RT | [RT4](cores/radix-rt4/) | CoreMark |

SMP 検証には Vivado XSIM と Arm GNU ツールが必要です。`make sim-smp` で全 9 件を実行します。

[IP revision](IP_REVISION) · [Apache-2.0](LICENSE) · [Policy](PATENT_AND_TRADEMARK_POLICY.md)
