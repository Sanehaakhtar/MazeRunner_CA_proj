# test_render.asm -- Phase 3 test entry. Set TR_DEMO to 1 for the interactive demo.
.eqv TR_DEMO 0
.data
tr_pass: .asciz "RENDER PASS\n"
tr_fail: .asciz "FAIL "
.text
main:
    la   t0, muted
    li   t1, 1
    sw   t1, 0(t0)
    # ---- build maze ----
    la   s0, maze
    li   s1, 0                      # idx
tr_build:
    andi t0, s1, 31                 # x
    srli t1, s1, 5                  # y
    li   t2, CELL_FLOOR
    li   t3, 30
    bge  t0, t3, tr_wall
    beqz t0, tr_wall
    beqz t1, tr_wall
    li   t3, 24
    bge  t1, t3, tr_wall
    or   t3, t0, t1
    andi t3, t3, 1
    bnez t3, tr_set                 # not both even -> floor
    andi t3, t0, 1
    bnez t3, tr_set
    andi t3, t1, 1
    bnez t3, tr_set
tr_wall:
    li   t2, CELL_WALL
tr_set:
    add  t4, s0, s1
    sb   t2, 0(t4)
    addi s1, s1, 1
    li   t0, MAZE_CELLS
    blt  s1, t0, tr_build
    li   t2, CELL_COIN
    sb   t2, 99(s0)                 # (3,3) = 3*32+3
    li   t2, CELL_KEY
    sb   t2, 165(s0)                # (5,5)
    li   t2, CELL_CLOCK
    sb   t2, 103(s0)                # (7,3)
    li   t2, CELL_EXIT
    sb   t2, 765(s0)                # (29,23) = 736+29
    la   t0, player_x
    li   t1, 1
    sw   t1, 0(t0)
    la   t0, player_y
    sw   t1, 0(t0)
    la   t0, enemy_count
    sw   t1, 0(t0)
    la   t0, enemy_x
    li   t1, 3
    sw   t1, 0(t0)
    la   t0, enemy_y
    li   t1, 1
    sw   t1, 0(t0)
    la   t0, cur_theme
    la   t1, theme_tbl
    sw   t1, 0(t0)
    la   t0, fog_radius
    sw   zero, 0(t0)
    jal  ren_reset
    jal  ren_frame
    li   s11, TR_DEMO
    bnez s11, tr_demo
    # ---- test 1: plain wall (0,5): wall above+below, no speckle ----
    li   a0, 0
    li   a1, 12
    jal  tr_px
    li   t0, 0x2E7D32
    li   s2, 1
    bne  a0, t0, tr_failed
    li   a0, 1
    li   a1, 8
    jal  tr_px
    li   s2, 2
    li   t0, C_PLAYER
    beq  a0, t0, tr_t3
    li   t0, C_PLAYER2
    bne  a0, t0, tr_failed
tr_t3:
    li   a0, 3
    li   a1, 8
    jal  tr_px
    li   s2, 3
    li   t0, C_ENEMY
    beq  a0, t0, tr_t4
    li   t0, 0xFF8A80               # chasing flicker colour (enemy is 2 from player)
    bne  a0, t0, tr_failed
tr_t4:
    li   a0, 29
    li   a1, 30
    jal  tr_px
    li   s2, 4
    li   t0, C_EXIT_LOCKED
    bne  a0, t0, tr_failed
    # ---- fog test ----
    la   t0, cur_theme
    la   t1, theme_tbl
    addi t1, t1, 24
    sw   t1, 0(t0)
    la   t0, fog_radius
    li   t1, 3
    sw   t1, 0(t0)
    jal  ren_reset
    jal  ren_frame
    li   a0, 20
    li   a1, 27
    jal  tr_px
    li   s2, 5
    bnez a0, tr_failed
    li   a0, 2
    li   a1, 8
    jal  tr_px
    li   s2, 6
    beqz a0, tr_failed
    # ---- move test ----
    la   t0, player_x
    li   t1, 3
    sw   t1, 0(t0)
    la   t0, frame_count
    lw   t1, 0(t0)
    addi t1, t1, 1
    sw   t1, 0(t0)
    jal  ren_frame
    li   a0, 1
    li   a1, 8
    jal  tr_px
    li   s2, 7
    beqz a0, tr_failed              # seen cell must stay lit/remembered (shading varies)
tr_ok:
    la   a0, tr_pass
    li   a7, 4
    ecall
    li   a7, 10
    ecall
tr_failed:
    la   a0, tr_fail
    li   a7, 4
    ecall
    mv   a0, s2
    li   a7, 1
    ecall
    li   a0, 10
    li   a7, 11
    ecall
    li   a7, 10
    ecall

# tr_px: a0=x, a1=y (screen) -> a0 = colour read from display memory
tr_px:
    slli t0, a1, 5
    add  t0, t0, a0
    slli t0, t0, 2
    li   t1, DISPLAY
    add  t0, t0, t1
    lw   a0, 0(t0)
    ret

# interactive demo: WASD moves the player
tr_demo:
tr_demo_loop:
    jal  core_read_key
    li   s3, 0                      # dx
    li   s4, 0                      # dy
    li   t0, KEY_W
    bne  a0, t0, tr_d1
    li   s4, -1
tr_d1:
    li   t0, KEY_S
    bne  a0, t0, tr_d2
    li   s4, 1
tr_d2:
    li   t0, KEY_A
    bne  a0, t0, tr_d3
    li   s3, -1
tr_d3:
    li   t0, KEY_D
    bne  a0, t0, tr_d4
    li   s3, 1
tr_d4:
    la   t0, player_x
    lw   t1, 0(t0)
    add  a0, t1, s3
    la   t0, player_y
    lw   t2, 0(t0)
    add  a1, t2, s4
    mv   s5, a0
    mv   s6, a1
    slli t3, a1, 5
    add  t3, t3, a0
    la   t4, maze
    add  t4, t4, t3
    lbu  t4, 0(t4)
    li   t5, CELL_WALL
    beq  t4, t5, tr_d5
    la   t0, player_x
    sw   s5, 0(t0)
    la   t0, player_y
    sw   s6, 0(t0)
tr_d5:
    la   t0, frame_count
    lw   t1, 0(t0)
    addi t1, t1, 1
    sw   t1, 0(t0)
    jal  ren_frame
    li   a0, 30
    jal  core_sleep
    j    tr_demo_loop
