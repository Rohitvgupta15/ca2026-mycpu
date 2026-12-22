// SPDX-License-Identifier: MIT
// quiz-arith: write the routines of Problem C of the quiz here, in RV32I
// assembly. The contracts are in quiz-arith.h; the checks in main.c say what each
// routine must compute, and `make -C <task> quiz` prints what it costs.
//
// Rules: base RV32I only (no M, no CSR, no ecall: scripts/quiz-check.py reads this
// object file); a0 and a1 carry the arguments and the results; s0 to s11 and sp
// must come back as they were; a routine may call another one of this file.
// Every routine below returns zeros, so every check fails until you replace it.

    .text

# a * b mod 2^32: 4 bits per pass, the 4 bits handled side by side.
# Uses t0..t6, a3 (keeps a2, a4, a5 for quiz_qmul15).
    .globl quiz_mulu
    .type quiz_mulu, @function
quiz_mulu:
    bgeu    a0, a1, 1f
    mv      t0, a0
    mv      a0, a1
    mv      a1, t0
1:  li      t1, 0
    beqz    a1, 3f
2:  slli    t0, a1, 31
    slli    t2, a1, 30
    slli    t3, a1, 29
    slli    t4, a1, 28
    srai    t0, t0, 31
    srai    t2, t2, 31
    srai    t3, t3, 31
    srai    t4, t4, 31
    slli    t5, a0, 1
    slli    t6, a0, 2
    slli    a3, a0, 3
    and     t0, t0, a0
    and     t2, t2, t5
    and     t3, t3, t6
    and     t4, t4, a3
    add     t1, t1, t0
    add     t2, t2, t3
    srli    a1, a1, 4
    add     t1, t1, t4
    slli    a0, a0, 4
    add     t1, t1, t2
    bnez    a1, 2b
3:  mv      a0, t1
    ret
    .size quiz_mulu, .-quiz_mulu

# Q15 product, rounded half away from zero: sign * ((|a|*|b| + 2^14) >> 15).
    .globl quiz_qmul15
    .type quiz_qmul15, @function
quiz_qmul15:
    srai    t0, a0, 31
    srai    t1, a1, 31
    xor     a2, a0, a1
    xor     a0, a0, t0
    xor     a1, a1, t1
    sub     a0, a0, t0
    sub     a1, a1, t1
    mv      a5, ra
    jal     quiz_mulu
    lui     t0, 4
    srai    t1, a2, 31
    add     a0, a0, t0
    mv      ra, a5
    srli    a0, a0, 15
    xor     a0, a0, t1
    sub     a0, a0, t1
    ret
    .size quiz_qmul15, .-quiz_qmul15

# n / d, n % d: align d under n, then one subtract step per quotient bit; loops unrolled x2.
    .globl quiz_udivmod
    .type quiz_udivmod, @function
quiz_udivmod:
    bltu    a0, a1, 9f
    mv      t0, a1
    li      t1, 1
    slli    t2, a1, 1
1:  bltz    t0, 2f
    bltu    a0, t2, 2f
    slli    t1, t1, 1
    mv      t0, t2
    slli    t2, t2, 1
    bltz    t0, 2f
    bltu    a0, t2, 2f
    slli    t1, t1, 1
    mv      t0, t2
    slli    t2, t2, 1
    j       1b
2:  li      t3, 0
3:  bltu    a0, t0, 4f
    sub     a0, a0, t0
    or      t3, t3, t1
4:  srli    t1, t1, 1
    srli    t0, t0, 1
    beqz    t1, 8f
    bltu    a0, t0, 5f
    sub     a0, a0, t0
    or      t3, t3, t1
5:  srli    t1, t1, 1
    srli    t0, t0, 1
    bnez    t1, 3b
8:  mv      a1, a0
    mv      a0, t3
    ret
9:  mv      a1, a0
    li      a0, 0
    ret
    .size quiz_udivmod, .-quiz_udivmod

# floor(sqrt(x)) and the remainder, bit by bit, unrolled x2.
    .globl quiz_isqrt
    .type quiz_isqrt, @function
quiz_isqrt:
    lui     t2, 0x40000
    srli    t0, a0, 16
    li      t1, 0
    bnez    t0, 1f
    lui     t2, 4
1:  bgeu    a0, t2, 2f
    srli    t2, t2, 2
    bnez    t2, 1b
    j       3f
2:  add     t3, t1, t2
    srli    t4, t2, 2
    srli    t1, t1, 1
    bltu    a0, t3, 4f
    sub     a0, a0, t3
    add     t1, t1, t2
4:  beqz    t4, 3f
    add     t3, t1, t4
    srli    t2, t4, 2
    srli    t1, t1, 1
    bltu    a0, t3, 5f
    sub     a0, a0, t3
    add     t1, t1, t4
5:  bnez    t2, 2b
3:  mv      a1, a0
    mv      a0, t1
    ret
    .size quiz_isqrt, .-quiz_isqrt

# Leading zeros: steps 16, 8, 4, then the top nibble from a 2-bit table in 0x55AC.
    .globl quiz_clz5
    .type quiz_clz5, @function
quiz_clz5:
    srli    t0, a0, 16
    lui     t2, 5
    seqz    a1, t0
    addi    t2, t2, 0x5ac
    slli    a1, a1, 4
    sll     a0, a0, a1
    srli    t0, a0, 24
    seqz    t1, t0
    slli    t1, t1, 3
    sll     a0, a0, t1
    add     a1, a1, t1
    srli    t0, a0, 28
    seqz    t1, t0
    slli    t1, t1, 2
    sll     a0, a0, t1
    add     a1, a1, t1
    srli    t0, a0, 28
    slli    t0, t0, 1
    srl     t2, t2, t0
    andi    t2, t2, 3
    add     a0, a1, t2
    ret
    .size quiz_clz5, .-quiz_clz5

# min(a, b) without a branch.
    .globl quiz_smin
    .type quiz_smin, @function
quiz_smin:
    slt     t0, a0, a1
    xor     t1, a0, a1
    neg     t0, t0
    and     t1, t1, t0
    xor     a0, a1, t1
    ret
    .size quiz_smin, .-quiz_smin