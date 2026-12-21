// SPDX-License-Identifier: MIT
// T4 Q3: csrr minstret in every iteration, and a younger add that reads
// its result. 100 iterations; addi is 3 instructions before bnez so the
// loop branch does not stall. main returns 0.

    .text
    .globl main
    .type main, @function
main:
    li      t0, 100
    li      t1, 0
    nop
    nop
    nop
    nop
1:
#ifdef MYCPU_NO_ZICSR
    li      a1, 0              // no Zicsr in this build (T1, T2)
#else
    csrr    a1, minstret       // serializing
#endif
    add     t1, t1, a1         // reads the csrr result
    addi    t0, t0, -1
    nop
    nop
    bnez    t0, 1b
    nop
    nop
    nop
    nop
    li      a0, 0
    ret
    .size main, . - main
