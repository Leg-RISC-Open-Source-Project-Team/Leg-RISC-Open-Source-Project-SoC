<div align="center">

<img src="./assets/leg_risc_horizontal.svg" width="420" alt="Leg RISC Logo" />

# Leg RISC — SoC とシステム検証

Radix コアと LegFabric-MC / LegSCU / LegSLC 相互接続を用いた異種 SMP・AMP、MCU、Linux、FPGA の実装例。

[简体中文](./README.md) · [English](./README.en.md) · **日本語** · [組織ホーム](https://github.com/Leg-RISC-Open-Source-Project-Team) · [ISA リポジトリ](https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-ISA) · [IP](https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-IP)

[![CI](https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-SoC/actions/workflows/ci.yml/badge.svg)](https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-SoC/actions/workflows/ci.yml)

</div>

### Quick Start

```bash
git clone https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-SoC.git
cd Leg-RISC-Open-Source-Project-SoC
python prepare.py
python socs/leg-soc-biglittle/run_smp.py 11 24 26
```

初回は指定の IP を取得して検証します。ローカル版は `python prepare.py ../Leg-RISC-Open-Source-Project-IP` で指定できます。

## システム一覧

| 構成 | コア | 検証 |
|---|---|---|
| [big.LITTLE](socs/leg-soc-biglittle/) | Max9 + Max0Performance | [XSIM 1+1 · 2+1 · 2+2 · 2+4 · 2+6](socs/leg-soc-biglittle/SIMULATION.md) |
| [**Leg-SoC-RT4-E3**](./socs/leg-soc-rt4-e3/) | RT4 + Embedded3 | 32 CRC · 5 サイクル FIQ |
| MCU | [Embedded0](socs/radix-embedded0/) · [0Plus](socs/radix-embedded0plus/) · [3](socs/radix-embedded3/) | FreeRTOS |
| SMP | [Max0](socs/radix-max0/) · [Max0Performance](socs/radix-max0-performance/) · [LegFabric-MC](socs/leg-fabric-mc/) | LDREX / STREX |
| Linux | [Max9](socs/radix-max9/linux_soc/) | Zynq-7020 |
| RT | [RT4](socs/radix-rt4/) | CoreMark |

SMP 検証には Vivado XSIM と Arm GNU ツールが必要です。`make sim-smp` で全 9 件を実行します。

[IP revision](IP_REVISION) · [Apache-2.0](LICENSE) · [Policy](PATENT_AND_TRADEMARK_POLICY.md)
