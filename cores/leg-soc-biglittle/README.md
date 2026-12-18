# Leg SoC big.LITTLE SMP

## Mixed processor simulation

The parameterized [cluster](rtl/leg_soc_biglittle_4c.sv) supports 2 through 8 CPUs.
Set `USE_MAX9=1` to instantiate `NUM_BIG` out-of-order Max9s followed by
`NUM_LITTLE` single-issue Max0Performance cores. Both groups must be nonempty.
The original four-core firmware uses the default `USE_MAX9=0` and two issue
widths of Max0Performance. Use the mixed firmware with the mixed configuration.

From the IP repository root, put Python 3.8+, Arm GNU Embedded tools
(`arm-none-eabi-gcc`, `arm-none-eabi-objcopy`) and Vivado Simulator
(`xvlog`, `xelab`, `xsim`) on PATH. No FPGA or synthesis step is involved.

```sh
make sim-smp
# Equivalent full suite
python cores/leg-soc-biglittle/run_smp.py
# Selected cases
python cores/leg-soc-biglittle/run_smp.py 11 22 24 26
```

The numbered cases encode big then little CPU count. Logs and generated
ROMs live in `build/<case>/`. Additional cases are `21`, `scu` (standalone
monitor), `max9` (standalone CPU), `pair` (original 1+1) and `legacy`
(original 2+2). See [simulation results](SIMULATION.md).

### Interconnect contract

- One outstanding registered write per CPU. The [arbiter](https://github.com/Leg-RISC-Open-Source-Project-Team/Leg-RISC-Open-Source-Project-IP/blob/main/cores/leg-scu/rtl/leg_write_arbiter.sv)
  advances past the actual winner. A continuously requesting CPU wins within
  N cycles. SRAM and MMIO share this write channel. Reads use independent
  zero-wait ports. Only an accepted SRAM write forwards enabled bytes.
- LegSCU broadcasts one write-through invalidation per accepted SRAM write.
  A queued store also blocks a competing STREX on its word, even before it
  wins arbitration. The waiting store generates no early snoop or forwarding.
  Max9 keeps taking invalidations while its ROB is stalled.
- At PERIPHBASE (default `0x1F000000`), offset `0x04` reads the enabled
  coherency mask in bits 11:4 and CPU count minus one in bits 2:0.
  Offsets `0x10/14/18/1C` count broadcasts, accepted exclusive operations,
  rejected exclusive operations and cycles with at least one stalled writer.
  At `0x20`, bit 16 selects Max9, bits 15:8 and 7:0 give big and little counts.
- [Firmware](sw/mixed.S) passes an integer accumulator around the CPU ring,
  stresses byte lanes and retries exclusive increments. The eight-core case
  also polls CPU0's IAR for SGI 3 from CPU7 and checks EOI. The [testbench](tb/tb_mixed.sv)
  checks every increment against SRAM, the per-CPU totals, byte lanes, snoop
  counts, held write payload and bounded arbitration.
- Scope is a single-clock shared SRAM model. There is no shared L2, external
  DDR timing, ACE/CHI interface or Linux boot test for the mixed configuration.
  The ring tests data handoff. Full task context migration and FP/MMU tests
  in the legacy firmware remain separate.

## Original 1+1 platform

Clean-room **1+1 Transparent Heterogeneous SMP** platform with zero proprietary ARM IKS/CCI hardware switcher. Both Big (`capacity-dmips-mhz = <1024>`) and Little (`capacity-dmips-mhz = <600>`) cores are exposed equally under unified `LegSCU` + `LegDIC`, delegating all scheduling to open-source RISC-V / mainline Linux capacity-aware software.

### Contents

- `rtl/leg_soc_biglittle.sv`: 1+1 coherent cluster (`Core 0` Big dual-issue + `Core 1` Little single-issue, unified `LegSCU` + `LegDIC`).
- `sw/leg_rv_het_sched.c`: Open-source RISC-V-style capacity-aware heterogeneous scheduler (`fits_capacity`, live `taskset 0 ↔ 1` hot-migration via `SGI #0`, `LDREX/STREX` + `LegSCU` snoop stress).
- `linux/leg-biglittle-1p1.dts`: Mainline Linux Device Tree with `capacity-dmips-mhz = <1024>` / `<600>`.
- `linux/leg_smp_ops.c` & `linux/leg_biglittle_defconfig`: Mainline Linux `CONFIG_SMP` + `asym_cpu_capacity` + `CONFIG_ENERGY_MODEL` bring-up glue (`SCU_BOOT_RELEASE`).
