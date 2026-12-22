// SPDX-License-Identifier: MIT
// quiz-nn: write the routines of Problem E of the quiz here, in RV32I assembly.
// The contracts are in quiz-nn.h; the checks in main.c say what each routine
// must compute, and `make -C <task> quiz` prints what it costs.
//
// Rules: base RV32I only (no M, no CSR, no ecall: scripts/quiz-check.py reads this
// object file); a0 and a1 carry the arguments and the results; s0 to s11 and sp
// must come back as they were; a routine may call another one of this file.
// quiz_states (the array of states) is defined by main.c: use
// lui/addi with %hi(quiz_states) and %lo(quiz_states). The tables of the network
// come in through the pointer in a1 of quiz_net.
// Every routine below returns zeros, so every check fails until you replace it.

    .text

# p * 1197 + o, 1197 = 9 * 133: 9p = p + 8p, then 133q = q + 4q + 128q.
    .globl quiz_rank
    .type quiz_rank, @function
quiz_rank:
    slli    t0, a0, 3
    add     a0, a0, t0
    slli    t0, a0, 2
    slli    t1, a0, 7
    add     a0, a0, t0
    add     a0, a0, a1
    add     a0, a0, t1
    ret
    .size quiz_rank, .-quiz_rank

# quiz_states + 130 * i, 130i = 128i + 2i.
    .globl quiz_slot
    .type quiz_slot, @function
quiz_slot:
    slli    t0, a0, 7
    slli    a0, a0, 1
    add     a0, a0, t0
    lui     t1, %hi(quiz_states)
    add     a0, a0, t1
    addi    a0, a0, %lo(quiz_states)
    ret
    .size quiz_slot, .-quiz_slot

# 130 bytes = 32 words + 1 halfword: 8 loads, then 8 stores, four times.
    .macro COPY8 off
    lw      t0, \off(a1)
    lw      t1, \off+4(a1)
    lw      t2, \off+8(a1)
    lw      t3, \off+12(a1)
    lw      t4, \off+16(a1)
    lw      t5, \off+20(a1)
    lw      t6, \off+24(a1)
    lw      a2, \off+28(a1)
    sw      t0, \off(a0)
    sw      t1, \off+4(a0)
    sw      t2, \off+8(a0)
    sw      t3, \off+12(a0)
    sw      t4, \off+16(a0)
    sw      t5, \off+20(a0)
    sw      t6, \off+24(a0)
    sw      a2, \off+28(a0)
    .endm

    .globl quiz_state_copy
    .type quiz_state_copy, @function
quiz_state_copy:
    lui     t0, %hi(quiz_states)
    addi    t0, t0, %lo(quiz_states)
    slli    t1, a0, 7
    slli    a0, a0, 1
    add     a0, a0, t1
    add     a0, a0, t0
    slli    t1, a1, 7
    slli    a1, a1, 1
    add     a1, a1, t1
    add     a1, a1, t0
    COPY8   0
    COPY8   32
    COPY8   64
    COPY8   96
    lh      t0, 128(a1)
    sh      t0, 128(a0)
    ret
    .size quiz_state_copy, .-quiz_state_copy

# a * b, b in -4096..4096: |b| through shift-and-add (4 bits per pass), then the sign.
# Uses only t0, t1, t2 (and a0, a1).
    .globl quiz_mul16
    .type quiz_mul16, @function
quiz_mul16:
    srai    t2, a1, 31
    xor     a1, a1, t2
    sub     a1, a1, t2
    li      t1, 0
    beqz    a1, 3f
2:  slli    t0, a1, 31
    srai    t0, t0, 31
    and     t0, t0, a0
    add     t1, t1, t0
    slli    a0, a0, 1
    slli    t0, a1, 30
    srai    t0, t0, 31
    and     t0, t0, a0
    add     t1, t1, t0
    slli    a0, a0, 1
    slli    t0, a1, 29
    srai    t0, t0, 31
    and     t0, t0, a0
    add     t1, t1, t0
    slli    a0, a0, 1
    slli    t0, a1, 28
    srai    t0, t0, 31
    and     t0, t0, a0
    add     t1, t1, t0
    slli    a0, a0, 1
    srli    a1, a1, 4
    bnez    a1, 2b
3:  xor     a0, t1, t2
    sub     a0, a0, t2
    ret
    .size quiz_mul16, .-quiz_mul16

# net of the appendix: acc = B2<<12; acc += V[j] * act(((W[j]*u)>>12) + B[j]); return acc>>12.
# State kept in a2..a7, t3..t6, which quiz_mul16 does not touch.
    .globl quiz_net
    .type quiz_net, @function
quiz_net:
    mv      a7, ra
    mv      a3, a0              # u
    mv      a2, a1              # cursor: p + 2j
    lh      a4, 48(a1)          # B2
    slli    a4, a4, 12          # acc
    addi    a5, a1, 16          # end of W
    addi    a6, a1, 50          # TAB
1:  lh      a0, 0(a2)           # W[j]
    mv      a1, a3
    jal     quiz_mul16          # W[j] * u
    lh      t3, 16(a2)          # B[j]
    srai    a0, a0, 12
    add     t3, a0, t3          # z
    lui     t4, 4
    add     t3, t3, t4          # t = z + 16384
    srai    t4, t3, 31          # t < 0 -> 0
    not     t4, t4
    and     t3, t3, t4
    lui     t5, 8
    addi    t5, t5, -1          # 32767
    slt     t4, t5, t3          # t > 32767 -> 32767
    neg     t4, t4
    xor     t0, t3, t5
    and     t0, t0, t4
    xor     t3, t3, t0
    srli    t4, t3, 10          # i
    andi    t5, t3, 1023        # f
    slli    t4, t4, 1
    add     t4, a6, t4          # &TAB[i]
    lh      t6, 0(t4)           # TAB[i]
    lh      a0, 2(t4)           # TAB[i+1]
    mv      a1, t5
    sub     a0, a0, t6
    jal     quiz_mul16          # (TAB[i+1] - TAB[i]) * f
    srai    a0, a0, 10
    add     a1, a0, t6          # act(z)
    lh      a0, 32(a2)          # V[j]
    jal     quiz_mul16
    addi    a2, a2, 2
    add     a4, a4, a0
    bne     a2, a5, 1b
    srai    a0, a4, 12
    mv      ra, a7
    ret
    .size quiz_net, .-quiz_net

# dfs(n, x) = dfs(n-1, x) + (x ^ n), dfs(0, x) = x. One 16-byte frame per level.
    .globl quiz_dfs
    .type quiz_dfs, @function
quiz_dfs:
    beqz    a0, 1f
    xor     t0, a1, a0
    addi    sp, sp, -16
    sw      ra, 12(sp)
    sw      t0, 8(sp)
    addi    a0, a0, -1
    jal     quiz_dfs
    lw      t0, 8(sp)
    lw      ra, 12(sp)
    addi    sp, sp, 16
    add     a0, a0, t0
    ret
1:  mv      a0, a1
    ret
    .size quiz_dfs, .-quiz_dfs