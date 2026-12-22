// SPDX-License-Identifier: MIT
// quiz-enc: write the instruction builders of Problem A of the quiz here, in RV32I
// assembly. The contracts are in quiz-enc.h; the checks in main.c say what each
// routine must return, and `make -C <task> quiz` prints what it costs.
//
// Rules: base RV32I only (no M, no CSR, no ecall: scripts/quiz-check.py reads this
// object file); the arguments are in a0, a1, ... and the word comes back in a0; s0 to
// s11 and sp must come back as they were; a routine may call another one of this file.
// Every routine below returns zero, so every check fails until you replace it.

    .text

    .globl quiz_mk_i
    .type quiz_mk_i, @function
quiz_mk_i:
    slli    a4, a4, 20
    slli    a3, a3, 15
    slli    a1, a1, 12
    slli    a2, a2, 7
    or      a0, a0, a4
    or      a3, a3, a1
    or      a0, a0, a2
    or      a0, a0, a3
    ret
    .size quiz_mk_i, .-quiz_mk_i

    .globl quiz_mk_s
    .type quiz_mk_s, @function
quiz_mk_s:
    andi    t0, a3, -32         # imm[31:5]
    andi    t1, a3, 31          # imm[4:0]
    slli    a2, a2, 20
    slli    a1, a1, 15
    slli    t0, t0, 20          # imm[11:5] -> 31:25
    slli    t1, t1, 7           # imm[4:0] -> 11:7
    slli    a0, a0, 12
    ori     a2, a2, 0x23
    or      a1, a1, t0
    or      a2, a2, t1
    or      a0, a0, a1
    or      a0, a0, a2
    ret
    .size quiz_mk_s, .-quiz_mk_s

    .globl quiz_mk_b
    .type quiz_mk_b, @function
quiz_mk_b:
    andi    t0, a3, 0x7e0       # off[10:5]
    srli    t1, a3, 12          # off[12] at bit 0
    srli    t2, a3, 11          # off[11] at bit 0
    andi    t3, a3, 0x1e        # off[4:1]
    slli    t0, t0, 20
    slli    t1, t1, 31
    andi    t2, t2, 1
    slli    a2, a2, 20
    slli    a1, a1, 15
    slli    a0, a0, 12
    or      t3, t3, t2
    or      a2, a2, t0
    or      a1, a1, t1
    slli    t3, t3, 7
    ori     a0, a0, 0x63
    or      a2, a2, a1
    or      a0, a0, t3
    or      a0, a0, a2
    ret
    .size quiz_mk_b, .-quiz_mk_b

    .globl quiz_mk_j
    .type quiz_mk_j, @function
quiz_mk_j:
    lui     t0, 0xff            # 0x000ff000
    srli    t2, a1, 11          # off[11] at bit 0
    andi    t1, a1, 0x7fe       # off[10:1]
    srli    t3, a1, 20          # off[20] at bit 0
    and     t0, a1, t0          # off[19:12] in place
    andi    t2, t2, 1
    slli    t3, t3, 31
    slli    a0, a0, 7
    or      t1, t1, t2
    or      t0, t0, t3
    ori     a0, a0, 0x6f
    slli    t1, t1, 20
    or      a0, a0, t0
    or      a0, a0, t1
    ret
    .size quiz_mk_j, .-quiz_mk_j

    .globl quiz_mk_u
    .type quiz_mk_u, @function
quiz_mk_u:
    slli    a2, a2, 12
    slli    a1, a1, 7
    or      a0, a0, a2
    or      a0, a0, a1
    ret
    .size quiz_mk_u, .-quiz_mk_u