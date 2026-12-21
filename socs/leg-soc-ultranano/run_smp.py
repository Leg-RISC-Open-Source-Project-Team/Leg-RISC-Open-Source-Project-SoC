# SPDX-License-Identifier: Apache-2.0
import os
import shutil
import struct
import subprocess
import sys
from pathlib import Path

root = Path(__file__).resolve().parent
os.chdir(root)
common = '../radix-embedded3/rtl/'
perf = '../radix-max0-performance/rtl/'
big = '../radix-max9/rtl/'
files = [common + 'legv7_' + name + '.sv' for name in ('pkg','alu_shifter','a32_decoder','t32_decoder')]
files += ['../../common/legv7/leg_vfp_fpu.sv', *[big+name+'.sv' for name in
          ('leg_fast_div','leg_bp_tagescl','leg_dsb_cache','leg_mmu_tlb','leg_cache_hier','max9_core')], '../leg-scu/rtl/leg_scu.sv', '../leg-scu/rtl/leg_write_arbiter.sv']
files += [perf+'radix_max0_perf_'+name+'.sv' for name in ('vfp','dual_decoder','core')]
files += ['rtl/leg_soc_biglittle_4c.sv']

def run(tool, *args):
    path = shutil.which(tool)
    if not path:
        sys.exit('Missing on PATH: '+tool)
    subprocess.run([path, *args], check=True)

def simulate(tb, sources, signature, params=()):
    run('xvlog', '-sv', *params, *sources)
    run('xelab', tb, '-s', 'sim')
    run('xsim', 'sim', '-runall')
    log = Path('xsim.log').read_text(errors='replace')
    if signature not in log or 'Fatal:' in log or 'ERROR:' in log:
        sys.exit('Simulation failed: ' + str(Path.cwd() / 'xsim.log'))


cases = ('scu', 'max9', '11', '21', '22', '24', '26', 'pair', 'legacy')
for case in sys.argv[1:] or cases:
    if case not in cases:
        sys.exit('Unknown case: ' + case)
    build = root / 'build' / case
    build.mkdir(parents=True, exist_ok=True)
    os.chdir(build)
    if case == 'scu':
        simulate('tb_leg_scu', ['../../../leg-scu/rtl/leg_scu.sv',
                                '../../../leg-scu/tb/tb_leg_scu.sv'], '[PASS]')
        continue
    if case == 'max9':
        m9 = root.parent / 'radix-max9'
        rom = Path('sw/baremetal')
        rom.mkdir(parents=True, exist_ok=True)
        shutil.copy(m9 / 'sw/baremetal/max9_rom.hex', rom)
        sources = (m9 / 'tb/filelist.f').read_text().splitlines()
        simulate('tb_max9', ['../../../radix-max9/' + f for f in sources if f], '[PASS]')
        continue
    shutil.copytree(root / 'sw', 'sw', dirs_exist_ok=True)
    legacy = case in ('legacy', 'pair')
    tb = {'legacy': 'tb_leg_soc_biglittle_full', 'pair': 'tb_leg_soc_biglittle'}.get(case, 'tb_mixed')
    if not legacy:
        run('arm-none-eabi-gcc','-nostdlib','-Wl,-Ttext=0','-mcpu=cortex-a7','-marm',
            '-DNCPU='+str(sum(map(int,case))), 'sw/mixed.S','-o','mixed.elf')
        run('arm-none-eabi-objcopy','-O','binary','mixed.elf','mixed.bin')
        with open('mixed.hex','w') as out:
            for (word,) in struct.iter_unpack('<I',Path('mixed.bin').read_bytes()):
                print('%08x'%word,file=out)
        Path('config.sv').write_text(f'`define NB {case[0]}\n`define NL {case[1]}\n')
    sources = ['../../' + f for f in files]
    if case == 'pair':
        sources.append('../../rtl/leg_soc_biglittle.sv')
    sources.append('../../tb/' + tb + '.sv')
    simulate(tb, sources, 'PASS=1 FAIL=0' if legacy else 'MIXED PASS',
             [] if legacy else ['config.sv'])
