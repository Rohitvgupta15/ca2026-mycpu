// SPDX-License-Identifier: MIT
// quiz-sine: write the routines of Problem D of the quiz here, in RV32I
// assembly. The contracts are in quiz-sine.h; the checks in main.c say what each
// routine must compute, and `make -C <task> quiz` prints what it costs.
//
// Rules: base RV32I only (no M, no CSR, no ecall: scripts/quiz-check.py reads this
// object file); a0 and a1 carry the arguments and the results; s0 to s11 and sp
// must come back as they were; a routine may call another one of this file.
// The harness gives no table: the coefficients A, B and C of quiz_sinq are yours
// to derive and to place (quiz-sine.h says how), and so is Q = 1024.
// Every routine below returns zeros, so every check fails until you replace it.

    .text

    .globl quiz_f32_to_bf16
    .type quiz_f32_to_bf16, @function
quiz_f32_to_bf16:
    lui     t1, 8
    srli    t0, a0, 16
    addi    t1, t1, -1          # 0x7FFF
    andi    t0, t0, 1           # lowest kept bit
    add     t0, t0, t1
    add     a0, a0, t0
    srli    a0, a0, 16
    ret
    .size quiz_f32_to_bf16, .-quiz_f32_to_bf16

# neg = bit 11; p = angle & 0x7FF; r = p if p <= 1024, else 2048 - p.
       .globl quiz_fold
    .type quiz_fold, @function
quiz_fold:
    srli    a1, a0, 11
    slli    t0, a0, 21
    andi    a1, a1, 1           # neg = bit 11
    srai    t0, t0, 31          # m = -1 if bit 10 is set, else 0
    xor     t1, a0, t0
    sub     t1, t1, t0          # m = -1: -angle; m = 0: angle
    andi    a0, t1, 0x7ff       # r
    ret
    .size quiz_fold, .-quiz_fold

# (x * y) >> 15: 4 bits per pass, side by side. Uses t0..t6, a3.
    .globl quiz_mulq15
    .type quiz_mulq15, @function
quiz_mulq15:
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
3:  srli    a0, t1, 15
    ret
    .size quiz_mulq15, .-quiz_mulq15

# The quiz's Horner steps; u, u2 and ra kept in a4, a5, a7 (quiz_mulq15 does not touch them).
    .globl quiz_sinq
    .type quiz_sinq, @function
quiz_sinq:
    mv      a7, ra
    slli    a4, a0, 5           # u
    mv      a0, a4
    mv      a1, a4
    jal     quiz_mulq15         # u2
    mv      a5, a0
    li      a1, 2269            # C
    jal     quiz_mulq15
    li      t2, 20922           # B
    sub     a1, t2, a0
    mv      a0, a5
    jal     quiz_mulq15
    li      t2, 51421           # A
    sub     a1, t2, a0
    mv      a0, a4
    jal     quiz_mulq15         # p
    mv      ra, a7
    ret
    .size quiz_sinq, .-quiz_sinq