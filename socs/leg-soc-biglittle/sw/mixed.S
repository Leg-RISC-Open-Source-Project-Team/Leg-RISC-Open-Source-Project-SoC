/* SPDX-License-Identifier: Apache-2.0
 * Shared A32 image. Pass a task accumulator around the ring, then contend
 * for one exclusive word. SRAM: count, turn, accumulator, done[0..3].
 */
.syntax unified
.arm
.global _start
_start:
    mrc p15,0,r4,c0,c0,5
    and r4,r4,#7
    mov r5,#0x20000000
    mov r6,#0x1f000000
    mov r7,#0x40000000
    mov r0,#0x40
    mcr p15,0,r0,c1,c0,1
    mov r0,#4
    mcr p15,0,r0,c1,c0,0
    cmp r4,#0
    bne ring
    mov r0,#1
    str r0,[r6]
    mov r0,#((1<<NCPU)-1)
    str r0,[r6,#8]
ring:
    mov r8,#8
wait_turn:
    ldr r0,[r5,#4]
    cmp r0,r4
    bne wait_turn
    ldr r1,[r5,#8]
    add r1,r1,r4
    add r1,r1,#1
    str r1,[r5,#8]
    add r2,r4,#1
    cmp r2,#NCPU
    moveq r2,#0
    str r2,[r5,#4]
    subs r8,r8,#1
    bne wait_turn
    /* Independent streams saturate the single snoop channel. Each CPU
     * owns one byte in a shared word. All lanes must survive merging. */
    add r9,r5,#48
    add r9,r9,r4
    mov r8,#32
burst:
    strb r8,[r9]
    strb r8,[r9]
    strb r8,[r9]
    strb r8,[r9]
    subs r8,r8,#1
    bne burst
    mov r8,#64
retry:
    ldrex r0,[r5]
    add r0,r0,#1
    strex r1,r0,[r5]
    cmp r1,#0
    bne retry
    subs r8,r8,#1
    bne retry
    add r3,r5,r4,lsl #2
    mov r0,#1
    str r0,[r3,#12]
#if NCPU == 8
    /* Source 7 exercises the high SGI source bit. Interrupts stay masked
     * at the CPU: CPU0 checks the IAR, writes EOI and checks deassertion. */
    cmp r4,#7
    bne check_primary
    add r10,r6,#0x1000
    movw r0,#3
    movt r0,#1
    str r0,[r10,#0xf00]
check_primary:
#endif
    cmp r4,#0
    bne park
    mov r3,#0
wait_all:
    add r2,r5,r3,lsl #2
    ldr r0,[r2,#12]
    cmp r0,#1
    bne wait_all
    add r3,r3,#1
    cmp r3,#NCPU
    bne wait_all
#if NCPU == 8
    add r10,r6,#0x1000
    mov r0,#1
    str r0,[r10]
    str r0,[r6,#0x100]
    mov r0,#8
    str r0,[r10,#0x100]
    movw r2,#0x1c03
wait_sgi:
    ldr r0,[r6,#0x10c]
    cmp r0,r2
    bne wait_sgi
    str r0,[r6,#0x110]
    movw r2,#1023
    ldr r0,[r6,#0x10c]
    cmp r0,r2
    bne fail
#endif
    ldr r0,[r5]
    cmp r0,#(64*NCPU)
    bne fail
    ldr r0,[r5,#8]
    cmp r0,#(4*NCPU*(NCPU+1))
    bne fail
    movw r0,#0xc0de
    movt r0,#0xb164
    b finish
fail:
    movw r0,#1
    movt r0,#0xfa11
finish:
    str r0,[r7]
park:
    b park
