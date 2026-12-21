<div align="center">

<img src="./assets/leg_risc_horizontal.svg" width="420" alt="Leg RISC Logo" />

# Leg RISC — SoC 与系统验证

集成 Leg Radix 处理器与 LegFabric-MC / LegSCU 互联，提供大小核 SMP、异构 AMP、MCU、Linux 和 FPGA 示例。

**简体中文** · [English](./README.en.md) · [日本語](./README.ja.md) · [工作组首页](https://github.com/Leg-RISC-Open-Source-Project-Team) · [ISA 仓库](https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-ISA) · [IP](https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-IP)

[![CI](https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-SoC/actions/workflows/ci.yml/badge.svg)](https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-SoC/actions/workflows/ci.yml)

</div>

### Quick Start

```bash
git clone https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-SoC.git
cd Leg-RISC-Open-Source-Project-SoC
python prepare.py
python socs/leg-soc-ultranano/run_smp.py 11 24 26
```

首次运行会拉取固定版本的 IP 并校验文件。已有本地源码可用 `python prepare.py ../Leg-RISC-Open-Source-Project-IP`。

> LegSLC 和配套 SRAM 仅通过独立 IP 仿真，尚未接入处理器或 SoC。处理器核尚未使用 common/prim/。

## 系统一览

| 平台 | 组成 | 验证 |
|---|---|---|
| [ultra.NANO](socs/leg-soc-ultranano/) | Max9 + Max0Performance | [XSIM 1+1 · 2+1 · 2+2 · 2+4 · 2+6](socs/leg-soc-ultranano/SIMULATION.md) |
| [**Leg-SoC-RT4-E3**](./socs/leg-soc-rt4-e3/) | RT4 + Embedded3 | 32 CRC · 5 拍 FIQ |
| MCU | [Embedded0](socs/radix-embedded0/) · [0Plus](socs/radix-embedded0plus/) · [3](socs/radix-embedded3/) | FreeRTOS |
| SMP | [Max0](socs/radix-max0/) · [Max0Performance](socs/radix-max0-performance/) · [LegFabric-MC](socs/leg-fabric-mc/) | LDREX / STREX |
| Linux-Ready VMM/MMU 行为验收（未引导完整内核） | [Max9](socs/radix-max9/linux_soc/) | Zynq-7020 |
| RT | [RT4](socs/radix-rt4/) | CoreMark |

大小核仿真需要 Vivado XSIM 和 Arm GNU 工具链。运行 `make sim-smp` 可执行全部 9 项回归。

[IP revision](IP_REVISION) · [Apache-2.0](LICENSE) · [Policy](PATENT_AND_TRADEMARK_POLICY.md)

---

架构取舍、专利核验和验收由人负责。AI 协助编写 RTL、测试向量和三语文档。验证结论以 QEMU 锁步、Verilator / XSIM 仿真、综合或实板报告为准。
