# =====================================================================
#  engine_after.s  --  Part 3 test program (optimized routines)
#  Runs two engine routines of MAZE RUNNER with fixed inputs:
#    R1 ui_num_to_digits : score -> 4 decimal digits (repeated subtraction)
#    R2 act_enemy_at     : collision check, is an enemy on cell (x,y)?
#  Base RV32I only: no ecall, mul or div. Ends by running off the end.
#  Expected digits_out: 0000 0007 0059 4071 9999
#  Expected hit_out   : 3 0 4 0
# =====================================================================
.data
values:       .word 0, 7, 59, 4071, 9999
queries:      .word 7, 7,  1, 1,  20, 15,  3, 5      # (x, y) pairs
# same order as src/globals.asm
enemy_count:  .word 4
enemy_period: .word 12
enemy_timer:  .word 0
enemy_x:      .word 3, 10, 7, 20
enemy_y:      .word 4, 2, 7, 15
hit_out:      .word 0, 0, 0, 0
digits_out:   .word 0, 0, 0, 0, 0                    # 5 results x 4 bytes

.text
# ---------------------------------------------------------------
# main
#   Purpose : call R1 for 5 values and R2 for 4 cells, store the results
#   Inputs  : values, queries, enemy_* arrays
#   Outputs : digits_out, hit_out
#   Changes : a0, a1, ra, s0-s2 and the t registers used by R1 and R2
# ---------------------------------------------------------------
main:
    la   s0, values
    la   s1, digits_out
    li   s2, 5
m_digits:
    lw   a0, 0(s0)
    mv   a1, s1
    jal  ra, ui_num_to_digits
    addi s0, s0, 4
    addi s1, s1, 4
    addi s2, s2, -1
    bnez s2, m_digits
    la   s0, queries
    la   s1, hit_out
    li   s2, 4
m_hits:
    lw   a0, 0(s0)
    lw   a1, 4(s0)
    jal  ra, act_enemy_at
    sw   a0, 0(s1)
    addi s0, s0, 8
    addi s1, s1, 4
    addi s2, s2, -1
    bnez s2, m_hits
    j    program_end

# ---------------------------------------------------------------
# R1 ui_num_to_digits
#   Inputs  : a0 = value 0..9999, a1 = address of 4-byte buffer
#   Outputs : buffer = thousands, hundreds, tens, units
#   Changes : a0, t0, t1
# ---------------------------------------------------------------
ui_num_to_digits:
    li   t0, 1000
    li   t1, 0
    blt  a0, t0, ui_n2d_kd
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_kd
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_kd
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_kd
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_kd
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_kd
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_kd
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_kd
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_kd
    sub  a0, a0, t0
    addi t1, t1, 1
ui_n2d_kd:
    sb   t1, 0(a1)
    li   t0, 100
    li   t1, 0
    blt  a0, t0, ui_n2d_hd
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_hd
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_hd
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_hd
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_hd
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_hd
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_hd
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_hd
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_hd
    sub  a0, a0, t0
    addi t1, t1, 1
ui_n2d_hd:
    sb   t1, 1(a1)
    li   t0, 10
    li   t1, 0
    blt  a0, t0, ui_n2d_td
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_td
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_td
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_td
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_td
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_td
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_td
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_td
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_td
    sub  a0, a0, t0
    addi t1, t1, 1
ui_n2d_td:
    sb   t1, 2(a1)
    sb   a0, 3(a1)
    ret

# ---------------------------------------------------------------
# R2 act_enemy_at
#   Inputs  : a0 = x, a1 = y
#   Outputs : a0 = enemy index + 1, or 0 if none
#   Changes : a0, t0-t6
# ---------------------------------------------------------------
act_enemy_at:
    la   t6, enemy_x            # one base address for all three arrays
    lw   t0, 0(t6)              # x of enemies 0..3, loaded back to back
    lw   t1, 4(t6)
    lw   t2, 8(t6)
    lw   t3, 12(t6)
    lw   t4, -12(t6)            # enemy_count
    beq  t0, a0, act_ea_x0      # rare: fall through when x differs
act_ea_1:
    beq  t1, a0, act_ea_x1
act_ea_2:
    beq  t2, a0, act_ea_x2
act_ea_3:
    beq  t3, a0, act_ea_x3
act_ea_none:
    li   a0, 0
    ret
act_ea_x0:                      # same column as enemy 0: check y
    lw   t5, 16(t6)
    blez t4, act_ea_none        # slot not in use (also fills the load slot)
    bne  t5, a1, act_ea_1
    li   a0, 1
    ret
act_ea_x1:
    lw   t5, 20(t6)
    li   t0, 2
    blt  t4, t0, act_ea_none
    bne  t5, a1, act_ea_2
    li   a0, 2
    ret
act_ea_x2:
    lw   t5, 24(t6)
    li   t0, 3
    blt  t4, t0, act_ea_none
    bne  t5, a1, act_ea_3
    li   a0, 3
    ret
act_ea_x3:
    lw   t5, 28(t6)
    li   t0, 4
    blt  t4, t0, act_ea_none
    bne  t5, a1, act_ea_none
    li   a0, 4
    ret

program_end:
    nop
