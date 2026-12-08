# =====================================================================
#  test_maze.asm  --  Phase 2 test entry (prefix tmaze_)
# =====================================================================
.data
tmaze_seeds:   .word 0x1234, 0xBEEF, 0x0F0F
tmaze_chars:   .asciz ".#$KET"
tmaze_off:     .word -32, 1, 32, -1
tmaze_vis:     .space 800
tmaze_queue:   .space 3200
tmaze_s_seed:  .asciz "=== SEED "
tmaze_s_nl:    .asciz "\n"
tmaze_s_reach: .asciz "reachable/open = "
tmaze_s_slash: .asciz " / "
tmaze_s_cp:    .asciz "CONNECTED PASS\n"
tmaze_s_cf:    .asciz "CONNECTED FAIL\n"
tmaze_s_ip:    .asciz "ITEMS PASS\n"
tmaze_s_if:    .asciz "ITEMS FAIL\n"
tmaze_s_bp:    .asciz "BOUNDS PASS\n"
tmaze_s_bf:    .asciz "BOUNDS FAIL\n"
.text

main:
    la   t0, muted
    li   t1, 1
    sw   t1, 0(t0)
    li   s0, 0
tmaze_main_loop:
    li   t0, 3
    bge  s0, t0, tmaze_main_done
    la   a0, tmaze_s_seed
    li   a7, 4
    ecall
    addi a0, s0, 1
    li   a7, 1
    ecall
    la   a0, tmaze_s_nl
    li   a7, 4
    ecall
    slli t0, s0, 2
    la   t1, tmaze_seeds
    add  t1, t1, t0
    lw   t2, 0(t1)
    la   t3, rng_state
    sw   t2, 0(t3)
    jal  tmaze_run
    addi s0, s0, 1
    j    tmaze_main_loop
tmaze_main_done:
    li   a7, 10
    ecall

# ---------------------------------------------------------------
# tmaze_run : generate, print, and run all checks for one maze
# ---------------------------------------------------------------
tmaze_run:
    addi sp, sp, -48
    sw   ra, 44(sp)
    sw   s0, 40(sp)
    sw   s1, 36(sp)
    sw   s2, 32(sp)
    sw   s3, 28(sp)
    sw   s4, 24(sp)
    sw   s5, 20(sp)
    sw   s6, 16(sp)
    li   a0, 10
    jal  maze_generate
    li   a0, 8
    li   a1, 1
    jal  maze_place_items
    li   s2, 0                      # K count
    li   s3, 0                      # E count
    li   s4, 0                      # coin count
    li   s5, 0                      # non-wall count
    li   s6, 0                      # clock count
    li   s0, 0                      # y
tmaze_row:
    li   s1, 0                      # x
tmaze_col:
    mv   a0, s1
    mv   a1, s0
    jal  maze_get
    mv   t0, a0                     # cell
    li   t1, CELL_WALL
    beq  t0, t1, tmaze_cnt_done
    addi s5, s5, 1
    li   t1, CELL_KEY
    bne  t0, t1, tmaze_nk
    addi s2, s2, 1
tmaze_nk:
    li   t1, CELL_EXIT
    bne  t0, t1, tmaze_ne
    addi s3, s3, 1
tmaze_ne:
    li   t1, CELL_COIN
    bne  t0, t1, tmaze_nc
    addi s4, s4, 1
tmaze_nc:
    li   t1, CELL_CLOCK
    bne  t0, t1, tmaze_cnt_done
    addi s6, s6, 1
tmaze_cnt_done:
    la   t1, tmaze_chars
    add  t1, t1, t0
    lbu  a0, 0(t1)
    bnez t0, tmaze_pc               # only floor may become '@'
    la   t2, start_x
    lw   t3, 0(t2)
    bne  t3, s1, tmaze_pc
    la   t2, start_y
    lw   t3, 0(t2)
    bne  t3, s0, tmaze_pc
    li   a0, 64                     # '@'
tmaze_pc:
    li   a7, 11
    ecall
    addi s1, s1, 1
    li   t0, MAZE_W
    blt  s1, t0, tmaze_col
    li   a0, 10
    li   a7, 11
    ecall
    addi s0, s0, 1
    li   t0, MAZE_H
    blt  s0, t0, tmaze_row
    # connectivity
    jal  tmaze_bfs                  # a0 = reachable
    mv   s0, a0
    la   a0, tmaze_s_reach
    li   a7, 4
    ecall
    mv   a0, s0
    li   a7, 1
    ecall
    la   a0, tmaze_s_slash
    li   a7, 4
    ecall
    mv   a0, s5
    li   a7, 1
    ecall
    la   a0, tmaze_s_nl
    li   a7, 4
    ecall
    la   a0, tmaze_s_cf
    bne  s0, s5, tmaze_pcon
    la   a0, tmaze_s_cp
tmaze_pcon:
    li   a7, 4
    ecall
    # items: 1 key, 1 exit, 8 coins, 1 clock
    la   a0, tmaze_s_if
    li   t0, 1
    bne  s2, t0, tmaze_pit
    bne  s3, t0, tmaze_pit
    bne  s6, t0, tmaze_pit
    li   t0, 8
    bne  s4, t0, tmaze_pit
    la   a0, tmaze_s_ip
tmaze_pit:
    li   a7, 4
    ecall
    # bounds
    li   s0, 0                      # failures
    li   a0, -1
    li   a1, 5
    jal  maze_is_wall
    li   t0, 1
    beq  a0, t0, tmaze_b2
    addi s0, s0, 1
tmaze_b2:
    li   a0, 31
    li   a1, 3
    jal  maze_is_wall
    li   t0, 1
    beq  a0, t0, tmaze_b3
    addi s0, s0, 1
tmaze_b3:
    la   t0, start_x
    lw   a0, 0(t0)
    la   t0, start_y
    lw   a1, 0(t0)
    jal  maze_is_wall
    beqz a0, tmaze_b4
    addi s0, s0, 1
tmaze_b4:
    la   a0, tmaze_s_bf
    bnez s0, tmaze_pb
    la   a0, tmaze_s_bp
tmaze_pb:
    li   a7, 4
    ecall
    lw   ra, 44(sp)
    lw   s0, 40(sp)
    lw   s1, 36(sp)
    lw   s2, 32(sp)
    lw   s3, 28(sp)
    lw   s4, 24(sp)
    lw   s5, 20(sp)
    lw   s6, 16(sp)
    addi sp, sp, 48
    ret

# ---------------------------------------------------------------
# tmaze_bfs : flood fill from start over non-wall cells
#   Outputs : a0 = number of reachable cells
# ---------------------------------------------------------------
tmaze_bfs:
    la   t0, tmaze_vis
    li   t1, MAZE_CELLS
tmaze_bfs_clr:
    sb   zero, 0(t0)
    addi t0, t0, 1
    addi t1, t1, -1
    bnez t1, tmaze_bfs_clr
    la   t0, start_y
    lw   t1, 0(t0)
    slli t1, t1, MAZE_SHIFT
    la   t0, start_x
    lw   t2, 0(t0)
    add  t1, t1, t2                 # start index
    la   t3, tmaze_queue
    la   t4, tmaze_vis
    la   t5, maze
    sw   t1, 0(t3)
    li   a1, 1                      # tail
    li   a2, 0                      # head
    add  t0, t4, t1
    li   t6, 1
    sb   t6, 0(t0)
tmaze_bfs_loop:
    bge  a2, a1, tmaze_bfs_end
    slli t0, a2, 2
    add  t0, t0, t3
    lw   t1, 0(t0)                  # current index
    addi a2, a2, 1
    li   a3, 0                      # direction
tmaze_bfs_dir:
    slli t0, a3, 2
    la   t2, tmaze_off
    add  t2, t2, t0
    lw   t2, 0(t2)
    add  t2, t2, t1                 # neighbour index
    add  t0, t5, t2
    lbu  t6, 0(t0)
    li   t0, CELL_WALL
    beq  t6, t0, tmaze_bfs_next
    add  t0, t4, t2
    lbu  t6, 0(t0)
    bnez t6, tmaze_bfs_next
    li   t6, 1
    sb   t6, 0(t0)
    slli t0, a1, 2
    add  t0, t0, t3
    sw   t2, 0(t0)
    addi a1, a1, 1
tmaze_bfs_next:
    addi a3, a3, 1
    li   t0, 4
    blt  a3, t0, tmaze_bfs_dir
    j    tmaze_bfs_loop
tmaze_bfs_end:
    mv   a0, a1                     # every queued cell was reached
    ret
