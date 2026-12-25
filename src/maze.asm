# =====================================================================
#  maze.asm  --  Phase 2: random maze generator + queries  (prefix maze_)
#  DFS backtracker, then "braiding" (extra openings), then item placement.
# =====================================================================
.data
maze_stack:     .space 720          # 180 words: DFS stack of cell indices (y<<5|x)
maze_cand:      .space 16           # up to 4 candidate directions
maze_corner_x:  .word 1, 29, 1, 29
maze_corner_y:  .word 1, 1, 23, 23
.text

# ---------------------------------------------------------------
# maze_generate
#   Purpose : build a random perfect maze (DFS backtracker), then open
#             'braid' extra walls to create loops
#   Inputs  : a0 = braid count
#   Outputs : none (fills maze[])
#   Changes : ABI (a/t regs); s regs preserved
# ---------------------------------------------------------------
maze_generate:
    addi sp, sp, -48
    sw   ra, 44(sp)
    sw   s0, 40(sp)
    sw   s1, 36(sp)
    sw   s2, 32(sp)
    sw   s3, 28(sp)
    sw   s4, 24(sp)
    sw   s5, 20(sp)
    sw   s6, 16(sp)
    sw   s7, 12(sp)
    mv   s6, a0                     # braid count
    la   s4, maze                   # maze base
    la   s5, maze_stack             # stack base
    # 1. fill with walls
    mv   t0, s4
    li   t1, MAZE_CELLS
    li   t2, CELL_WALL
maze_gen_fill:
    sb   t2, 0(t0)
    addi t0, t0, 1
    addi t1, t1, -1
    bnez t1, maze_gen_fill
    # 2. push start cell (1,1)
    li   t0, 33                     # (1<<5)+1
    sw   t0, 0(s5)
    li   s0, 1                      # stack top (count)
    add  t1, s4, t0
    sb   zero, 0(t1)                # CELL_FLOOR = 0
    # 3. main DFS loop
maze_gen_loop:
    beqz s0, maze_gen_braid
    addi t0, s0, -1
    slli t0, t0, 2
    add  t0, t0, s5
    lw   t1, 0(t0)                  # cur index
    andi s1, t1, 31                 # cx
    srli s2, t1, 5                  # cy
    li   s3, 0                      # n candidates
    li   s7, 0                      # d
maze_gen_dir:
    li   t0, 4
    bge  s7, t0, maze_gen_dirs_done
    slli t1, s7, 2
    la   t2, dir_dx
    add  t2, t2, t1
    lw   t3, 0(t2)
    slli t3, t3, 1
    add  t3, t3, s1                 # nx
    la   t2, dir_dy
    add  t2, t2, t1
    lw   t4, 0(t2)
    slli t4, t4, 1
    add  t4, t4, s2                 # ny
    li   t5, 1
    blt  t3, t5, maze_gen_dnext
    blt  t4, t5, maze_gen_dnext
    li   t5, MAZE_MAX_X
    bgt  t3, t5, maze_gen_dnext
    li   t5, MAZE_MAX_Y
    bgt  t4, t5, maze_gen_dnext
    slli t5, t4, MAZE_SHIFT
    add  t5, t5, t3
    add  t5, t5, s4
    lbu  t6, 0(t5)
    li   t5, CELL_WALL
    bne  t6, t5, maze_gen_dnext
    la   t5, maze_cand
    add  t5, t5, s3
    sb   s7, 0(t5)
    addi s3, s3, 1
maze_gen_dnext:
    addi s7, s7, 1
    j    maze_gen_dir
maze_gen_dirs_done:
    bnez s3, maze_gen_carve
    addi s0, s0, -1                 # dead end: pop
    j    maze_gen_loop
maze_gen_carve:
    mv   a0, s3
    jal  core_rand
    la   t0, maze_cand
    add  t0, t0, a0
    lbu  s7, 0(t0)                  # chosen direction
    slli t1, s7, 2
    la   t2, dir_dx
    add  t2, t2, t1
    lw   t3, 0(t2)                  # dx
    la   t2, dir_dy
    add  t2, t2, t1
    lw   t4, 0(t2)                  # dy
    add  t5, s1, t3                 # wall between: x
    add  t6, s2, t4                 # wall between: y
    slli t6, t6, MAZE_SHIFT
    add  t6, t6, t5
    add  t6, t6, s4
    sb   zero, 0(t6)
    slli t3, t3, 1
    slli t4, t4, 1
    add  t3, t3, s1                 # nx
    add  t4, t4, s2                 # ny
    slli t4, t4, MAZE_SHIFT
    add  t4, t4, t3                 # new index
    add  t5, t4, s4
    sb   zero, 0(t5)
    slli t5, s0, 2
    add  t5, t5, s5
    sw   t4, 0(t5)                  # push
    addi s0, s0, 1
    j    maze_gen_loop

    # 4. braiding
maze_gen_braid:
    li   s0, 0                      # done
    li   s1, 0                      # tries
maze_gen_bloop:
    bge  s0, s6, maze_gen_end
    li   t0, 400
    bge  s1, t0, maze_gen_end
    addi s1, s1, 1
    li   a0, 29
    jal  core_rand
    addi s2, a0, 1                  # x
    li   a0, 23
    jal  core_rand
    addi s3, a0, 1                  # y
    slli t0, s3, MAZE_SHIFT
    add  t0, t0, s2
    add  t0, t0, s4                 # cell address
    lbu  t1, 0(t0)
    li   t2, CELL_WALL
    bne  t1, t2, maze_gen_bloop
    andi t3, s2, 1
    andi t4, s3, 1
    bnez t3, maze_gen_bodd
    # x even
    beqz t4, maze_gen_bloop         # both even: pillar, skip
    lbu  t5, -1(t0)
    bnez t5, maze_gen_bloop
    lbu  t5, 1(t0)
    bnez t5, maze_gen_bloop
    sb   zero, 0(t0)
    addi s0, s0, 1
    j    maze_gen_bloop
maze_gen_bodd:
    # x odd
    bnez t4, maze_gen_bloop         # both odd: cell, skip
    lbu  t5, -32(t0)
    bnez t5, maze_gen_bloop
    lbu  t5, 32(t0)
    bnez t5, maze_gen_bloop
    sb   zero, 0(t0)
    addi s0, s0, 1
    j    maze_gen_bloop
maze_gen_end:
    lw   ra, 44(sp)
    lw   s0, 40(sp)
    lw   s1, 36(sp)
    lw   s2, 32(sp)
    lw   s3, 28(sp)
    lw   s4, 24(sp)
    lw   s5, 20(sp)
    lw   s6, 16(sp)
    lw   s7, 12(sp)
    addi sp, sp, 48
    ret

# ---------------------------------------------------------------
# maze_place_items
#   Purpose : choose start/exit corners, place exit, key, coins, clocks
#   Inputs  : a0 = coins, a1 = clocks
#   Outputs : none (sets start_x/y, exit_x/y, player_x/y, maze cells)
#   Changes : ABI (a/t regs); s regs preserved
# ---------------------------------------------------------------
maze_place_items:
    addi sp, sp, -48
    sw   ra, 44(sp)
    sw   s0, 40(sp)
    sw   s1, 36(sp)
    sw   s2, 32(sp)
    sw   s3, 28(sp)
    sw   s4, 24(sp)
    sw   s5, 20(sp)
    sw   s6, 16(sp)
    mv   s0, a0                     # coins
    mv   s1, a1                     # clocks
    li   a0, 4
    jal  core_rand
    slli t0, a0, 2
    la   t1, maze_corner_x
    add  t1, t1, t0
    lw   t2, 0(t1)                  # sx
    la   t1, maze_corner_y
    add  t1, t1, t0
    lw   t3, 0(t1)                  # sy
    li   t4, 30
    sub  s2, t4, t2                 # ex
    li   t4, 24
    sub  s3, t4, t3                 # ey
    la   t0, start_x
    sw   t2, 0(t0)
    la   t0, player_x
    sw   t2, 0(t0)
    la   t0, start_y
    sw   t3, 0(t0)
    la   t0, player_y
    sw   t3, 0(t0)
    la   t0, exit_x
    sw   s2, 0(t0)
    la   t0, exit_y
    sw   s3, 0(t0)
    mv   a0, s2
    mv   a1, s3
    li   a2, CELL_EXIT
    jal  maze_set
    # Open the inner corner next to the exit. Without this, the locked
    # exit could be the only way through to the key (unwinnable maze).
    li   a0, 2
    li   t0, 1
    beq  s2, t0, maze_pi_ix         # exit on the left side: x = 2
    li   a0, 28
maze_pi_ix:
    li   a1, 2
    beq  s3, t0, maze_pi_iy         # exit on the top side: y = 2
    li   a1, 22
maze_pi_iy:
    li   a2, CELL_FLOOR
    jal  maze_set
    # key: up to 300 tries, far enough from the exit
    li   s6, 0                      # tries
maze_pi_key:
    li   a0, 14
    jal  maze_random_floor
    mv   s4, a0
    mv   s5, a1
    addi s6, s6, 1
    li   t0, 300
    bge  s6, t0, maze_pi_keyset     # out of tries: use last
    sub  t1, s4, s2
    bgez t1, maze_pi_kx
    neg  t1, t1
maze_pi_kx:
    sub  t2, s5, s3
    bgez t2, maze_pi_ky
    neg  t2, t2
maze_pi_ky:
    add  t1, t1, t2
    li   t0, 8
    blt  t1, t0, maze_pi_key
maze_pi_keyset:
    mv   a0, s4
    mv   a1, s5
    li   a2, CELL_KEY
    jal  maze_set
    # coins
maze_pi_coin:
    blez s0, maze_pi_clocks
    li   a0, 3
    jal  maze_random_floor
    li   a2, CELL_COIN
    jal  maze_set
    addi s0, s0, -1
    j    maze_pi_coin
    # clocks
maze_pi_clocks:
    blez s1, maze_pi_end
    li   a0, 8
    jal  maze_random_floor
    li   a2, CELL_CLOCK
    jal  maze_set
    addi s1, s1, -1
    j    maze_pi_clocks
maze_pi_end:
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
# maze_get
#   Purpose : read a maze cell
#   Inputs  : a0 = x, a1 = y
#   Outputs : a0 = cell (CELL_WALL if out of bounds)
#   Changes : a0, t0, t1
# ---------------------------------------------------------------
maze_get:
    li   t0, MAZE_W
    bgeu a0, t0, maze_get_oob
    li   t0, MAZE_H
    bgeu a1, t0, maze_get_oob
    slli t1, a1, MAZE_SHIFT
    add  t1, t1, a0
    la   t0, maze
    add  t0, t0, t1
    lbu  a0, 0(t0)
    ret
maze_get_oob:
    li   a0, CELL_WALL
    ret

# ---------------------------------------------------------------
# maze_set
#   Purpose : write a maze cell (ignored if out of bounds)
#   Inputs  : a0 = x, a1 = y, a2 = cell
#   Outputs : none
#   Changes : t0, t1
# ---------------------------------------------------------------
maze_set:
    li   t0, MAZE_W
    bgeu a0, t0, maze_set_end
    li   t0, MAZE_H
    bgeu a1, t0, maze_set_end
    slli t1, a1, MAZE_SHIFT
    add  t1, t1, a0
    la   t0, maze
    add  t0, t0, t1
    sb   a2, 0(t0)
maze_set_end:
    ret

# ---------------------------------------------------------------
# maze_is_wall                       (RV32I-only, no calls)
#   Purpose : tells if (x,y) blocks movement
#   Inputs  : a0 = x, a1 = y   (maze coords)
#   Outputs : a0 = 1 wall / out of bounds, 0 walkable
#   Changes : a0, t0, t1
# ---------------------------------------------------------------
maze_is_wall:
    li   t0, MAZE_W
    bgeu a0, t0, maze_isw_yes
    li   t0, MAZE_H
    bgeu a1, t0, maze_isw_yes
    slli t1, a1, MAZE_SHIFT
    add  t1, t1, a0
    la   t0, maze
    add  t0, t0, t1
    lbu  a0, 0(t0)
    addi a0, a0, -CELL_WALL         # 0 only when cell == CELL_WALL
    seqz a0, a0
    ret
maze_isw_yes:
    li   a0, 1
    ret

# ---------------------------------------------------------------
# maze_random_floor
#   Purpose : random CELL_FLOOR cell, not the start, at least minDist
#             (Manhattan) from the start; after 300 tries ignores distance
#   Inputs  : a0 = min Manhattan distance from start
#   Outputs : a0 = x, a1 = y
#   Changes : ABI (a/t regs); s regs preserved
# ---------------------------------------------------------------
maze_random_floor:
    addi sp, sp, -32
    sw   ra, 28(sp)
    sw   s0, 24(sp)
    sw   s1, 20(sp)
    sw   s2, 16(sp)
    sw   s3, 12(sp)
    mv   s0, a0                     # minDist
    li   s1, 0                      # tries
maze_rf_try:
    addi s1, s1, 1
    li   a0, 29
    jal  core_rand
    addi s2, a0, 1                  # x
    li   a0, 23
    jal  core_rand
    addi s3, a0, 1                  # y
    mv   a0, s2
    mv   a1, s3
    jal  maze_get
    bnez a0, maze_rf_try            # not CELL_FLOOR (0)
    la   t0, start_x
    lw   t1, 0(t0)
    la   t0, start_y
    lw   t2, 0(t0)
    sub  t3, s2, t1                 # |x - sx|
    bgez t3, maze_rf_ax
    neg  t3, t3
maze_rf_ax:
    sub  t4, s3, t2                 # |y - sy|
    bgez t4, maze_rf_ay
    neg  t4, t4
maze_rf_ay:
    bnez t3, maze_rf_notstart
    beqz t4, maze_rf_try            # it is the start cell
maze_rf_notstart:
    li   t5, 300
    bgt  s1, t5, maze_rf_done       # gave up on distance rule
    add  t3, t3, t4
    blt  t3, s0, maze_rf_try
maze_rf_done:
    mv   a0, s2
    mv   a1, s3
    lw   ra, 28(sp)
    lw   s0, 24(sp)
    lw   s1, 20(sp)
    lw   s2, 16(sp)
    lw   s3, 12(sp)
    addi sp, sp, 32
    ret
