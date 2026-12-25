# =====================================================================
#  actors.asm  --  player + enemies ("Sentinels")      prefix: act_
# =====================================================================
.eqv ACT_SAFE_DIST 8       # after a hit, enemies closer than this to the start are moved away
.text

# ---------------------------------------------------------------
# act_init
#   Purpose : reset player to start, load enemy settings from cur_cfg, spawn enemies
#   Inputs  : none (reads start_x/y, cur_cfg)
#   Outputs : none
#   Changes : ABI (a/t registers); s registers preserved
# ---------------------------------------------------------------
act_init:
    addi sp, sp, -32
    sw ra, 28(sp)
    sw s0, 24(sp)
    sw s1, 20(sp)
    la t0, start_x
    lw t1, 0(t0)
    la t0, player_x
    sw t1, 0(t0)
    la t0, start_y
    lw t1, 0(t0)
    la t0, player_y
    sw t1, 0(t0)
    la t0, has_key
    sw zero, 0(t0)
    la t0, level_won
    sw zero, 0(t0)
    la t0, invuln_frames
    sw zero, 0(t0)
    la t0, cur_cfg
    lw s0, 0(t0)
    lw t1, LC_ENEMIES(s0)
    li t2, MAX_ENEMIES
    ble t1, t2, act_init_cnt_ok
    mv t1, t2
act_init_cnt_ok:
    la t0, enemy_count
    sw t1, 0(t0)
    lw t1, LC_EPERIOD(s0)
    la t0, enemy_period
    sw t1, 0(t0)
    la t0, enemy_timer
    sw zero, 0(t0)
    li s1, 0
act_init_loop:
    la t0, enemy_count
    lw t1, 0(t0)
    bge s1, t1, act_init_done
    li a0, 10
    jal maze_random_floor
    slli t0, s1, 2
    la t1, enemy_x
    add t1, t1, t0
    sw a0, 0(t1)
    la t1, enemy_y
    add t1, t1, t0
    sw a1, 0(t1)
    li a0, 4
    jal core_rand
    slli t0, s1, 2
    la t1, enemy_dir
    add t1, t1, t0
    sw a0, 0(t1)
    addi s1, s1, 1
    j act_init_loop
act_init_done:
    lw s1, 20(sp)
    lw s0, 24(sp)
    lw ra, 28(sp)
    addi sp, sp, 32
    ret

# ---------------------------------------------------------------
# act_player_move
#   Purpose : try to move the player by (dx,dy); handle pickups, exit, sfx
#   Inputs  : a0 = dx, a1 = dy
#   Outputs : a0 = 1 moved, 0 blocked
#   Changes : ABI (a/t registers); s registers preserved
# ---------------------------------------------------------------
act_player_move:
    addi sp, sp, -32
    sw ra, 28(sp)
    sw s0, 24(sp)
    sw s1, 20(sp)
    sw s2, 16(sp)
    la t0, player_x
    lw t1, 0(t0)
    add s0, t1, a0              # s0 = nx
    la t0, player_y
    lw t1, 0(t0)
    add s1, t1, a1              # s1 = ny
    mv a0, s0
    mv a1, s1
    jal maze_get
    mv s2, a0                   # s2 = cell type
    li t0, CELL_WALL
    bne s2, t0, act_pm_notwall
    li a0, SFX_BUMP
    jal snd_play
    li a0, 0
    j act_pm_ret
act_pm_notwall:
    li t0, CELL_EXIT
    bne s2, t0, act_pm_go
    la t0, has_key
    lw t1, 0(t0)
    bnez t1, act_pm_go
    li a0, SFX_LOCKED
    jal snd_play
    li a0, 0
    j act_pm_ret
act_pm_go:
    la t0, player_x
    sw s0, 0(t0)
    la t0, player_y
    sw s1, 0(t0)
    slli t0, s1, 5
    add t0, t0, s0
    la t1, seen
    add t1, t1, t0
    lbu t2, 0(t1)
    ori t2, t2, TRAIL_BIT
    sb t2, 0(t1)
    li t0, CELL_COIN
    beq s2, t0, act_pm_coin
    li t0, CELL_KEY
    beq s2, t0, act_pm_key
    li t0, CELL_CLOCK
    beq s2, t0, act_pm_clock
    li t0, CELL_EXIT
    beq s2, t0, act_pm_exit
    li a0, SFX_STEP
    jal snd_play
    j act_pm_moved
act_pm_coin:
    mv a0, s0
    mv a1, s1
    li a2, CELL_FLOOR
    jal maze_set
    mv a0, s0
    mv a1, s1
    li a2, C_COIN
    jal ren_burst
    li a0, PTS_COIN
    jal act_add_score
    li a0, SFX_COIN
    jal snd_play
    j act_pm_moved
act_pm_key:
    mv a0, s0
    mv a1, s1
    li a2, CELL_FLOOR
    jal maze_set
    la t0, has_key
    li t1, 1
    sw t1, 0(t0)
    mv a0, s0
    mv a1, s1
    li a2, C_KEY
    jal ren_burst
    la t0, exit_x              # exit beacon burst
    lw a0, 0(t0)
    la t0, exit_y
    lw a1, 0(t0)
    li a2, C_EXIT_OPEN
    jal ren_burst
    li a0, PTS_KEY
    jal act_add_score
    li a0, SFX_KEY
    jal snd_play
    j act_pm_moved
act_pm_clock:
    mv a0, s0
    mv a1, s1
    li a2, CELL_FLOOR
    jal maze_set
    la t0, deadline_ms
    lw t1, 0(t0)
    li t2, CLOCK_BONUS_MS
    add t1, t1, t2
    sw t1, 0(t0)
    mv a0, s0
    mv a1, s1
    li a2, C_CLOCK
    jal ren_burst
    li a0, PTS_CLOCK
    jal act_add_score
    li a0, SFX_CLOCK
    jal snd_play
    j act_pm_moved
act_pm_exit:
    la t0, level_won
    li t1, 1
    sw t1, 0(t0)
act_pm_moved:
    li a0, 1
act_pm_ret:
    lw s2, 16(sp)
    lw s1, 20(sp)
    lw s0, 24(sp)
    lw ra, 28(sp)
    addi sp, sp, 32
    ret

# ---------------------------------------------------------------
# act_enemies_update
#   Purpose : every enemy_period frames, step each enemy (75% chase when close, else patrol)
#   Inputs  : none (reads/writes enemy_* globals, player_x/y)
#   Outputs : none
#   Changes : ABI (a/t registers); s registers preserved
#   Locals  : s0=i s1=ex s2=ey s3=chosen dir (-1 none) s4=free/cand mask
#             s5=current dir s6=best dist / cand count s7=dir loop counter
# ---------------------------------------------------------------
act_enemies_update:
    addi sp, sp, -48
    sw ra, 44(sp)
    sw s0, 40(sp)
    sw s1, 36(sp)
    sw s2, 32(sp)
    sw s3, 28(sp)
    sw s4, 24(sp)
    sw s5, 20(sp)
    sw s6, 16(sp)
    sw s7, 12(sp)
    la t0, enemy_timer
    lw t1, 0(t0)
    addi t1, t1, 1
    la t2, enemy_period
    lw t2, 0(t2)
    bge t1, t2, act_eu_go
    sw t1, 0(t0)                # not time yet
    j act_eu_done
act_eu_go:
    sw zero, 0(t0)
    li s0, 0
act_eu_next:
    la t0, enemy_count
    lw t1, 0(t0)
    bge s0, t1, act_eu_done
    slli t0, s0, 2
    la t1, enemy_x
    add t1, t1, t0
    lw s1, 0(t1)
    la t1, enemy_y
    add t1, t1, t0
    lw s2, 0(t1)
    la t1, enemy_dir
    add t1, t1, t0
    lw s5, 0(t1)
    andi s5, s5, 3
    # --- build mask of free directions ---
    li s4, 0
    li s7, 0
act_eu_free:
    li t0, 4
    bge s7, t0, act_eu_freedone
    slli t1, s7, 2
    la t0, dir_dx
    add t0, t0, t1
    lw t2, 0(t0)
    add a0, s1, t2
    la t0, dir_dy
    add t0, t0, t1
    lw t2, 0(t0)
    add a1, s2, t2
    jal maze_get
    li t0, CELL_WALL
    beq a0, t0, act_eu_free_next
    li t0, CELL_EXIT
    beq a0, t0, act_eu_free_next
    li t0, 1
    sll t0, t0, s7
    or s4, s4, t0
act_eu_free_next:
    addi s7, s7, 1
    j act_eu_free
act_eu_freedone:
    li s3, -1
    beqz s4, act_eu_apply       # boxed in: no move
    # --- Manhattan distance to player ---
    la t0, player_x
    lw t0, 0(t0)
    sub t0, s1, t0
    bgez t0, act_eu_ax
    neg t0, t0
act_eu_ax:
    la t1, player_y
    lw t1, 0(t1)
    sub t1, s2, t1
    bgez t1, act_eu_ay
    neg t1, t1
act_eu_ay:
    add t3, t0, t1
    li t4, CHASE_RANGE
    bgt t3, t4, act_eu_patrol
    li a0, 4
    jal core_rand
    beqz a0, act_eu_patrol      # 25 %: patrol anyway
    # --- chase: free dir minimising distance to player ---
    li s6, 9999
    li s7, 0
act_eu_ch_loop:
    li t0, 4
    bge s7, t0, act_eu_apply
    srl t0, s4, s7
    andi t0, t0, 1
    beqz t0, act_eu_ch_next
    slli t1, s7, 2
    la t0, dir_dx
    add t0, t0, t1
    lw t2, 0(t0)
    add t2, s1, t2              # tx
    la t0, dir_dy
    add t0, t0, t1
    lw t3, 0(t0)
    add t3, s2, t3              # ty
    la t0, player_x
    lw t0, 0(t0)
    sub t2, t2, t0
    bgez t2, act_eu_cx
    neg t2, t2
act_eu_cx:
    la t0, player_y
    lw t0, 0(t0)
    sub t3, t3, t0
    bgez t3, act_eu_cy
    neg t3, t3
act_eu_cy:
    add t2, t2, t3
    bge t2, s6, act_eu_ch_next
    mv s6, t2
    mv s3, s7
act_eu_ch_next:
    addi s7, s7, 1
    j act_eu_ch_loop
    # --- patrol ---
act_eu_patrol:
    addi t0, s5, 2
    andi t0, t0, 3              # t0 = reverse dir
    li t1, 1
    sll t1, t1, t0
    not t1, t1
    and t2, s4, t1              # t2 = candidates without reverse
    bnez t2, act_eu_cands
    mv s3, t0                   # dead end: turn around
    j act_eu_apply
act_eu_cands:
    mv s4, t2
    li s6, 0                    # count candidates
    li s7, 0
act_eu_cnt:
    li t0, 4
    bge s7, t0, act_eu_cntdone
    srl t0, s4, s7
    andi t0, t0, 1
    add s6, s6, t0
    addi s7, s7, 1
    j act_eu_cnt
act_eu_cntdone:
    srl t0, s4, s5
    andi t0, t0, 1
    beqz t0, act_eu_pick        # current dir not available
    li a0, 10
    jal core_rand
    li t0, 7
    bge a0, t0, act_eu_pick
    mv s3, s5                   # keep going straight
    j act_eu_apply
act_eu_pick:
    mv a0, s6
    jal core_rand
    mv t3, a0                   # k-th candidate
    li s7, 0
act_eu_find:
    li t0, 4
    bge s7, t0, act_eu_apply    # safety
    srl t0, s4, s7
    andi t0, t0, 1
    beqz t0, act_eu_find_next
    beqz t3, act_eu_found
    addi t3, t3, -1
act_eu_find_next:
    addi s7, s7, 1
    j act_eu_find
act_eu_found:
    mv s3, s7
    # --- apply the move ---
act_eu_apply:
    bltz s3, act_eu_after
    slli t1, s3, 2
    slli t0, s0, 2
    la t2, dir_dx
    add t2, t2, t1
    lw t2, 0(t2)
    add t2, s1, t2
    la t3, enemy_x
    add t3, t3, t0
    sw t2, 0(t3)
    la t2, dir_dy
    add t2, t2, t1
    lw t2, 0(t2)
    add t2, s2, t2
    la t3, enemy_y
    add t3, t3, t0
    sw t2, 0(t3)
    la t3, enemy_dir
    add t3, t3, t0
    sw s3, 0(t3)
act_eu_after:
    addi s0, s0, 1
    j act_eu_next
act_eu_done:
    lw s7, 12(sp)
    lw s6, 16(sp)
    lw s5, 20(sp)
    lw s4, 24(sp)
    lw s3, 28(sp)
    lw s2, 32(sp)
    lw s1, 36(sp)
    lw s0, 40(sp)
    lw ra, 44(sp)
    addi sp, sp, 48
    ret

# ---------------------------------------------------------------
# act_enemy_at           (RV32I-only: no mul/div/ecall, no calls)
#   Purpose : find an enemy standing on (x,y)
#   Inputs  : a0 = x, a1 = y
#   Outputs : a0 = enemy index + 1, or 0 if none
#   Changes : a0, t0-t6
#   Note    : loop fully unrolled for MAX_ENEMIES = 4 (Part 3). Relies on
#             enemy_count, enemy_x, enemy_y being in the globals.asm order.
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

# ---------------------------------------------------------------
# act_check_hit
#   Purpose : lose a life if an enemy is on the player (unless invulnerable)
#   Inputs  : none
#   Outputs : a0 = 1 if a life was lost, else 0
#   Changes : ABI
# ---------------------------------------------------------------
act_check_hit:
    addi sp, sp, -16
    sw ra, 12(sp)
    la t0, invuln_frames
    lw t0, 0(t0)
    bgtz t0, act_ch_no
    la t0, player_x
    lw a0, 0(t0)
    la t0, player_y
    lw a1, 0(t0)
    jal act_enemy_at
    beqz a0, act_ch_no
    jal act_lose_life
    li a0, 1
    j act_ch_ret
act_ch_no:
    li a0, 0
act_ch_ret:
    lw ra, 12(sp)
    addi sp, sp, 16
    ret

# ---------------------------------------------------------------
# act_lose_life
#   Purpose : lives--, flash, respawn at start, grant invulnerability,
#             and teleport any enemy camping near the start far away
#             (Manhattan < ACT_SAFE_DIST -> maze_random_floor(12)).
#   Inputs  : none
#   Outputs : none
#   Changes : ABI (s0 saved on stack)
# ---------------------------------------------------------------
act_lose_life:
    addi sp, sp, -16
    sw ra, 12(sp)
    sw s0, 8(sp)
    la t0, lives
    lw t1, 0(t0)
    addi t1, t1, -1
    sw t1, 0(t0)
    la t0, hud_dirty
    li t1, 1
    sw t1, 0(t0)
    li a0, SFX_HIT
    jal snd_play
    li a0, C_FLASH_HIT
    jal ren_flash
    la t0, player_x            # red burst where the player was hit
    lw a0, 0(t0)
    la t0, player_y
    lw a1, 0(t0)
    li a2, C_ENEMY
    jal ren_burst
    la t0, start_x
    lw t1, 0(t0)
    la t0, player_x
    sw t1, 0(t0)
    la t0, start_y
    lw t1, 0(t0)
    la t0, player_y
    sw t1, 0(t0)
    la t0, invuln_frames
    li t1, INVULN_FRAMES
    sw t1, 0(t0)
    # ---- anti spawn-camping: move enemies near the start away ----
    li s0, 0                   # enemy index
act_ll_eloop:
    la t0, enemy_count
    lw t0, 0(t0)
    bge s0, t0, act_ll_edone
    slli t1, s0, 2
    la t2, enemy_x
    add t2, t2, t1
    lw t3, 0(t2)
    la t4, start_x
    lw t4, 0(t4)
    sub t3, t3, t4
    bgez t3, act_ll_ax
    neg t3, t3
act_ll_ax:
    la t2, enemy_y
    add t2, t2, t1
    lw t5, 0(t2)
    la t4, start_y
    lw t4, 0(t4)
    sub t5, t5, t4
    bgez t5, act_ll_ay
    neg t5, t5
act_ll_ay:
    add t3, t3, t5             # Manhattan distance enemy -> start
    li t4, ACT_SAFE_DIST
    bge t3, t4, act_ll_enext
    li a0, 12
    jal maze_random_floor      # a0 = x, a1 = y (>= 12 from start)
    slli t1, s0, 2
    la t2, enemy_x
    add t2, t2, t1
    sw a0, 0(t2)
    la t2, enemy_y
    add t2, t2, t1
    sw a1, 0(t2)
act_ll_enext:
    addi s0, s0, 1
    j act_ll_eloop
act_ll_edone:
    la t0, need_full_redraw
    li t1, 1
    sw t1, 0(t0)
    lw s0, 8(sp)
    lw ra, 12(sp)
    addi sp, sp, 16
    ret

# ---------------------------------------------------------------
# act_add_score
#   Purpose : score = min(score + pts, SCORE_MAX); mark HUD dirty
#   Inputs  : a0 = points
#   Outputs : none
#   Changes : t0-t2
# ---------------------------------------------------------------
act_add_score:
    la t0, score
    lw t1, 0(t0)
    add t1, t1, a0
    li t2, SCORE_MAX
    ble t1, t2, act_as_ok
    mv t1, t2
act_as_ok:
    sw t1, 0(t0)
    la t0, hud_dirty
    li t1, 1
    sw t1, 0(t0)
    ret
