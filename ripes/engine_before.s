# =====================================================================
#  engine_before.s  --  Part 3 test program (routines as first written)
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
ui_n2d_k:
    blt  a0, t0, ui_n2d_kd
    sub  a0, a0, t0
    addi t1, t1, 1
    j    ui_n2d_k
ui_n2d_kd:
    sb   t1, 0(a1)
    li   t0, 100
    li   t1, 0
ui_n2d_h:
    blt  a0, t0, ui_n2d_hd
    sub  a0, a0, t0
    addi t1, t1, 1
    j    ui_n2d_h
ui_n2d_hd:
    sb   t1, 1(a1)
    li   t0, 10
    li   t1, 0
ui_n2d_t:
    blt  a0, t0, ui_n2d_td
    sub  a0, a0, t0
    addi t1, t1, 1
    j    ui_n2d_t
ui_n2d_td:
    sb   t1, 2(a1)
    sb   a0, 3(a1)
    ret

# ---------------------------------------------------------------
# R2 act_enemy_at
#   Inputs  : a0 = x, a1 = y
#   Outputs : a0 = enemy index + 1, or 0 if none
#   Changes : a0, t0-t5
# ---------------------------------------------------------------
act_enemy_at:
    la t0, enemy_count
    lw t0, 0(t0)                # t0 = count
    li t1, 0                    # t1 = i
    la t2, enemy_x
    la t3, enemy_y
act_ea_loop:
    bge t1, t0, act_ea_none
    lw t4, 0(t2)
    bne t4, a0, act_ea_next
    lw t5, 0(t3)
    bne t5, a1, act_ea_next
    addi a0, t1, 1
    ret
act_ea_next:
    addi t1, t1, 1
    addi t2, t2, 4
    addi t3, t3, 4
    j act_ea_loop
act_ea_none:
    li a0, 0
    ret

program_end:
    nop
