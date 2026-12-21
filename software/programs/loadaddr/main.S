// SPDX-License-Identifier: MIT
// T4 Q2: load-load (address). lw a1, 8(t2) loads the address of cell;
// lw s0, 0(a1) uses it as its address. 100 iterations; addi is 3 instructions
// before bnez so the loop branch does not stall. main returns 0.

    .text
    .globl main
    .type main, @function
main:
    addi    sp, sp, -16
    sw      ra, 12(sp)
    sw      s0, 8(sp)
    la      t2, cell
    sw      t2, 8(t2)          // cell+8 = &cell
    li      t0, 100
    nop
    nop
    nop
    nop
1:  lw      a1, 8(t2)          // producer: a1 = &cell
    lw      s0, 0(a1)          // consumer: address needs a1
    addi    t0, t0, -1
    nop
    nop
    bnez    t0, 1b
    nop
    nop
    nop
    nop
    li      a0, 0
    lw      s0, 8(sp)
    lw      ra, 12(sp)
    addi    sp, sp, 16
    ret
    .size main, . - main

    .data
    .balign 16
cell:
    .word 9, 0, 0, 0
