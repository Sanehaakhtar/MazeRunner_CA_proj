# test_actors.asm : Phase 4A test (maze/render/audio are stubs, maze_get = floor)
.data
t_move:   .asciz "MOVE PASS\n"
t_clamp:  .asciz "CLAMP PASS\n"
t_eat:    .asciz "ENEMYAT PASS\n"
t_hit:    .asciz "HIT PASS\n"
t_ai:     .asciz "AI PASS\n"
t_fail:   .asciz "FAIL at test "
t_nl:     .asciz "\n"

.text
.globl main
main:
    la t0, muted
    li t1, 1
    sw t1, 0(t0)
    la t0, player_x
    li t1, 5
    sw t1, 0(t0)
    la t0, player_y
    sw t1, 0(t0)
    la t0, cur_cfg
    la t1, level_cfg
    sw t1, 0(t0)

    # 1. move
    li a0, 1
    li a1, 0
    jal act_player_move
    li t0, 1
    bne a0, t0, tfail1
    la t0, player_x
    lw t1, 0(t0)
    li t2, 6
    bne t1, t2, tfail1
    la a0, t_move
    li a7, 4
    ecall

    # 2. clamp
    la t0, score
    sw zero, 0(t0)
    li a0, 9995
    jal act_add_score
    li a0, 10
    jal act_add_score
    la t0, score
    lw t1, 0(t0)
    li t2, 9999
    bne t1, t2, tfail2
    la a0, t_clamp
    li a7, 4
    ecall

    # 3. enemy_at
    la t0, enemy_count
    li t1, 2
    sw t1, 0(t0)
    la t0, enemy_x
    li t1, 2
    sw t1, 0(t0)
    li t1, 6
    sw t1, 4(t0)
    la t0, enemy_y
    li t1, 2
    sw t1, 0(t0)
    li t1, 5
    sw t1, 4(t0)
    li a0, 6
    li a1, 5
    jal act_enemy_at
    li t0, 2
    bne a0, t0, tfail3
    li a0, 1
    li a1, 1
    jal act_enemy_at
    bnez a0, tfail3
    la a0, t_eat
    li a7, 4
    ecall

    # 4. hit
    la t0, lives
    li t1, 3
    sw t1, 0(t0)
    la t0, invuln_frames
    sw zero, 0(t0)
    la t0, player_x
    li t1, 6
    sw t1, 0(t0)
    la t0, player_y
    li t1, 5
    sw t1, 0(t0)
    la t0, start_x
    li t1, 1
    sw t1, 0(t0)
    la t0, start_y
    sw t1, 0(t0)
    jal act_check_hit
    li t0, 1
    bne a0, t0, tfail4
    la t0, lives
    lw t1, 0(t0)
    li t2, 2
    bne t1, t2, tfail4
    la t0, player_x
    lw t1, 0(t0)
    li t2, 1
    bne t1, t2, tfail4
    la t0, player_y
    lw t1, 0(t0)
    bne t1, t2, tfail4
    la t0, invuln_frames
    lw t1, 0(t0)
    li t2, 40
    bne t1, t2, tfail4
    jal act_check_hit
    bnez a0, tfail4
    la a0, t_hit
    li a7, 4
    ecall

    # 5. AI: enemy 0 at (2,2) must move exactly one cell
    la t0, enemy_period
    li t1, 5
    sw t1, 0(t0)
    la t0, enemy_timer
    li t1, 4
    sw t1, 0(t0)
    la t0, enemy_x
    li t1, 2
    sw t1, 0(t0)
    li t1, 9
    sw t1, 4(t0)
    la t0, enemy_y
    li t1, 2
    sw t1, 0(t0)
    li t1, 9
    sw t1, 4(t0)
    la t0, enemy_dir
    li t1, 1
    sw t1, 0(t0)
    jal act_enemies_update
    la t0, enemy_x
    lw t1, 0(t0)
    addi t1, t1, -2
    bgez t1, ai_abs1
    neg t1, t1
ai_abs1:
    la t0, enemy_y
    lw t2, 0(t0)
    addi t2, t2, -2
    bgez t2, ai_abs2
    neg t2, t2
ai_abs2:
    add t1, t1, t2
    li t2, 1
    bne t1, t2, tfail5
    la a0, t_ai
    li a7, 4
    ecall
    li a7, 10
    ecall

tfail1:
    li s0, 1
    j tfail
tfail2:
    li s0, 2
    j tfail
tfail3:
    li s0, 3
    j tfail
tfail4:
    li s0, 4
    j tfail
tfail5:
    li s0, 5
tfail:
    la a0, t_fail
    li a7, 4
    ecall
    mv a0, s0
    li a7, 1
    ecall
    la a0, t_nl
    li a7, 4
    ecall
    li a7, 10
    ecall
