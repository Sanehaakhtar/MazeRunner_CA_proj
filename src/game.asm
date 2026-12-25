# =====================================================================
#  game.asm  --  game loop, levels, timer, states      prefix: game_
# =====================================================================
.data
game_pause_t:   .word 0
game_last_sec:  .word -1
game_start_lvl: .word 1         # start level picked in the main menu
# Same file as hiscore_file, spelled differently on purpose: if the load at
# startup finds no file, RARS 1.6 refuses to open that exact name again.
game_save_file: .asciz "./maze_hi.dat"
    .align 2
# Byte offsets from level_won (order of globals.asm). The main loop keeps
# &level_won in s1 and reaches these words with a single load or store.
.eqv GO_LIVES      -48
.eqv GO_LEVEL_WON  0
.eqv GO_FLARE      20
.eqv GO_INVULN     24
.eqv GO_FRAME      28
.eqv GO_HUD        96

.text

# ---------------------------------------------------------------
# game_main
#   Purpose : whole program flow: title -> levels -> end screens (never returns)
#   Inputs  : none
#   Outputs : never returns
#   Changes : everything (top-level)
# ---------------------------------------------------------------
game_main:
    addi sp, sp, -16
    sw ra, 12(sp)
    sw s0, 8(sp)
    sw s1, 4(sp)
    jal game_load_hiscore
game_main_title:
    jal ui_title_screen         # main menu: a0 = start level, 0 = EXIT
    beqz a0, game_main_exit
    la t0, game_start_lvl
    sw a0, 0(t0)
    jal core_seed_rng
game_main_newgame:
    la t0, score
    sw zero, 0(t0)
    la t0, lives
    li t1, START_LIVES
    sw t1, 0(t0)
    la t0, game_start_lvl       # level chosen in the menu
    lw t1, 0(t0)
    la t0, level
    sw t1, 0(t0)
    la t0, new_high
    sw zero, 0(t0)
game_main_level:
    jal game_load_level
    jal ui_level_intro
    jal game_play_level
    li t0, RES_WON
    beq a0, t0, game_main_won
    li t0, RES_DEAD
    beq a0, t0, game_main_dead
    mv s0, a0                   # s0 = result (survives the call)
    jal game_check_high         # quit/restart must keep a record score too
    li t0, RES_RESTART
    beq s0, t0, game_main_newgame
    j game_main_title           # RES_QUIT
game_main_won:
    la t0, time_left_ms
    lw t0, 0(t0)
    li t1, 1000
    divu t0, t0, t1
    li t1, PTS_PER_SEC
    mul s0, t0, t1              # s0 = time bonus
    la t0, lives
    lw t0, 0(t0)
    li t1, PTS_PER_LIFE
    mul s1, t0, t1              # s1 = life bonus
    mv a0, s0
    jal act_add_score
    mv a0, s1
    jal act_add_score
    la t0, cur_theme
    lw t0, 0(t0)
    lw a0, TH_ACCENT(t0)
    jal ren_wipe
    mv a0, s0
    mv a1, s1
    jal ui_level_clear
    la t0, level
    lw t1, 0(t0)
    addi t1, t1, 1
    sw t1, 0(t0)
    li t2, NUM_LEVELS
    ble t1, t2, game_main_level
    jal game_check_high
    jal ui_victory
    j game_main_title
game_main_dead:
    li a0, C_ENEMY
    jal ren_wipe
    jal game_check_high
    jal ui_game_over
    li t0, 1
    beq a0, t0, game_main_newgame
    j game_main_title
game_main_exit:                 # EXIT chosen in the menu: back to main -> ecall 10
    lw s1, 4(sp)
    lw s0, 8(sp)
    lw ra, 12(sp)
    addi sp, sp, 16
    ret

# ---------------------------------------------------------------
# game_check_high  (private)
#   Purpose : if score > high_score, store it, set new_high, save file
#   Inputs  : none
#   Outputs : none
#   Changes : ABI
# ---------------------------------------------------------------
game_check_high:
    addi sp, sp, -16
    sw ra, 12(sp)
    la t0, score
    lw t1, 0(t0)
    la t0, high_score
    lw t2, 0(t0)
    ble t1, t2, game_ch_done
    sw t1, 0(t0)
    la t0, new_high
    li t1, 1
    sw t1, 0(t0)
    jal game_save_hiscore
game_ch_done:
    lw ra, 12(sp)
    addi sp, sp, 16
    ret

# ---------------------------------------------------------------
# game_load_level
#   Purpose : set config/theme for 'level', build maze, items, enemies, timer
#   Inputs  : none (reads level)
#   Outputs : none
#   Changes : ABI; s registers preserved
# ---------------------------------------------------------------
game_load_level:
    addi sp, sp, -16
    sw ra, 12(sp)
    sw s0, 8(sp)
    la t0, level
    lw t0, 0(t0)
    addi t0, t0, -1             # i = level-1
    slli t1, t0, 5
    slli t2, t0, 2
    sub t1, t1, t2              # i*28
    la s0, level_cfg
    add s0, s0, t1              # s0 = cfg
    la t3, cur_cfg
    sw s0, 0(t3)
    slli t1, t0, 4
    slli t2, t0, 3
    add t1, t1, t2              # i*24
    la t2, theme_tbl
    add t2, t2, t1
    la t3, cur_theme
    sw t2, 0(t3)
    lw t1, LC_FOG(s0)
    la t3, fog_radius
    sw t1, 0(t3)
    lw a0, LC_BRAID(s0)
    jal maze_generate
    lw a0, LC_COINS(s0)
    lw a1, LC_CLOCKS(s0)
    jal maze_place_items
    jal act_init
    jal ren_reset
    lw t1, LC_TIME_MS(s0)
    la t3, time_limit_ms
    sw t1, 0(t3)
    la t3, time_left_ms
    sw t1, 0(t3)
    la t3, fog_radius
    lw t1, 0(t3)
    li t2, 0
    blez t1, game_ll_flares
    li t2, FLARES_PER_LVL
game_ll_flares:
    la t3, flares_left
    sw t2, 0(t3)
    la t3, flare_frames
    sw zero, 0(t3)
    la t3, hud_dirty
    li t1, 1
    sw t1, 0(t3)
    la t3, need_full_redraw
    sw t1, 0(t3)
    la t3, game_last_sec
    li t1, -1
    sw t1, 0(t3)
    lw s0, 8(sp)
    lw ra, 12(sp)
    addi sp, sp, 16
    ret

# ---------------------------------------------------------------
# game_play_level
#   Purpose : THE HOT LOOP. Main game loop: input -> update -> draw -> wait
#             (analysed in Part 2; one iteration per frame, FRAME_MS sleep)
#   Inputs  : none
#   Outputs : a0 = RES_WON / RES_DEAD / RES_RESTART / RES_QUIT
#   Changes : ABI; s registers preserved
#   Locals  : s0 = key pressed this frame, s1 = &level_won, s2 = hud_dirty
#   Note    : on a normal frame (no key, no hit) every branch falls through
# ---------------------------------------------------------------
game_play_level:
    addi sp, sp, -16
    sw ra, 12(sp)
    sw s0, 8(sp)
    sw s1, 4(sp)
    sw s2, 0(sp)
    li a0, C_BLACK
    jal core_clear_screen
    # ---------- level reveal: whole maze sweeps in, then darkness falls ----------
    jal ui_draw_hud
    jal ui_draw_timer_bar
    la t0, flare_frames             # flare on = every cell visible
    li t1, 1
    sw t1, 0(t0)
    li a0, SFX_FLARE
    jal snd_play
    jal ren_build_in
    la t0, fog_radius
    lw t0, 0(t0)
    beqz t0, game_pl_noreveal
    li a0, 900                      # fog levels: memorise the map!
    jal core_sleep
game_pl_noreveal:
    la t0, flare_frames
    sw zero, 0(t0)
    jal ren_reset                   # forget seen cells, force fog redraw
    jal core_time_ms                # timer starts after the reveal
    la t0, time_limit_ms
    lw t1, 0(t0)
    add a0, a0, t1
    la t0, deadline_ms
    sw a0, 0(t0)
    la t0, hud_dirty
    li t1, 1
    sw t1, 0(t0)
    la t0, need_full_redraw
    sw t1, 0(t0)
    la s1, level_won            # base address for the GO_* offsets
game_pl_loop:
    # ---------- frame counter + INPUT (keyboard poll inlined) ----------
    lw t1, GO_FRAME(s1)
    lui t0, 0xFFFF0             # KEY_CTRL = 0xFFFF0000 (fills the load slot)
    lw t2, 0(t0)                # bit 0 = key waiting
    addi t1, t1, 1
    sw t1, GO_FRAME(s1)
    andi t2, t2, 1
    bnez t2, game_pl_key
    # ---------- UPDATE ----------
game_pl_update:
    jal act_enemies_update
    jal act_check_hit
    bnez a0, game_pl_hit
game_pl_timer:
    jal game_update_timer
    bnez a0, game_pl_timeout
game_pl_effects:
    lw t1, GO_FLARE(s1)
    lw t2, GO_INVULN(s1)
    bgtz t1, game_pl_flare_t
game_pl_inv:
    bgtz t2, game_pl_inv_t
    # ---------- DRAW ----------
game_pl_draw:
    lw s2, GO_HUD(s1)           # loaded early: used only after the call
    jal ren_frame
    bnez s2, game_pl_hud
game_pl_bar:
    jal ui_draw_timer_bar
    jal snd_music_tick
    # ---------- WAIT (core_sleep inlined) ----------
    li a0, FRAME_MS
    li a7, 32
    ecall
    j game_pl_loop
    # ---------- key waiting (rare): decode it ----------
game_pl_key:
    jal core_read_key
    mv s0, a0
    li t0, KEY_W
    beq s0, t0, game_pl_up
    li t0, KEY_S
    beq s0, t0, game_pl_down
    li t0, KEY_A
    beq s0, t0, game_pl_left
    li t0, KEY_D
    beq s0, t0, game_pl_right
    li t0, KEY_P
    beq s0, t0, game_pl_pause
    li t0, KEY_F
    beq s0, t0, game_pl_flare
    li t0, KEY_M
    beq s0, t0, game_pl_mute
    li t0, KEY_R
    beq s0, t0, game_pl_restart
    li t0, KEY_Q
    beq s0, t0, game_pl_quit
    j game_pl_update
game_pl_up:
    li a0, 0
    li a1, -1
    j game_pl_move
game_pl_down:
    li a0, 0
    li a1, 1
    j game_pl_move
game_pl_left:
    li a0, -1
    li a1, 0
    j game_pl_move
game_pl_right:
    li a0, 1
    li a1, 0
game_pl_move:
    jal act_player_move
    jal act_check_hit
    lw t0, GO_LEVEL_WON(s1)     # only a move can win the level
    lw t1, GO_LIVES(s1)
    bnez t0, game_pl_won
    beqz t1, game_pl_dead
    j game_pl_update
game_pl_mute:
    jal snd_toggle_mute
    j game_pl_update
game_pl_flare:
    la t0, flares_left
    lw t1, 0(t0)
    blez t1, game_pl_update
    la t2, fog_radius
    lw t2, 0(t2)
    blez t2, game_pl_update
    addi t1, t1, -1
    sw t1, 0(t0)
    la t0, flare_frames
    li t1, FLARE_FRAMES
    sw t1, 0(t0)
    la t0, need_full_redraw
    li t1, 1
    sw t1, 0(t0)
    li a0, SFX_FLARE
    jal snd_play
    j game_pl_update
game_pl_pause:
    jal core_time_ms
    la t0, game_pause_t
    sw a0, 0(t0)
    jal ui_pause_overlay
game_pl_pwait:
    jal core_wait_key
    li t0, KEY_P
    beq a0, t0, game_pl_resume
    li t0, KEY_Q
    beq a0, t0, game_pl_quit
    li t0, KEY_M
    bne a0, t0, game_pl_pwait
    jal snd_toggle_mute
    j game_pl_pwait
game_pl_resume:
    jal core_time_ms
    la t0, game_pause_t
    lw t1, 0(t0)
    sub a0, a0, t1              # paused duration
    la t0, deadline_ms
    lw t1, 0(t0)
    add t1, t1, a0
    sw t1, 0(t0)                # push deadline back
    la t0, need_full_redraw
    li t1, 1
    sw t1, 0(t0)
    la t0, hud_dirty
    sw t1, 0(t0)
    j game_pl_update
    # ---------- rare events of the update step ----------
game_pl_hit:                    # an enemy touched the player
    lw t0, GO_LIVES(s1)
    beqz t0, game_pl_dead
    j game_pl_timer
game_pl_timeout:                # time ran out: costs a life, timer restarts
    jal act_lose_life
    lw t0, GO_LIVES(s1)
    beqz t0, game_pl_dead
    jal core_time_ms
    la t0, time_limit_ms
    lw t1, 0(t0)
    add a0, a0, t1
    la t0, deadline_ms
    sw a0, 0(t0)
    j game_pl_effects
game_pl_flare_t:                # flare lit: count down, redraw fog at the end
    addi t1, t1, -1
    sw t1, GO_FLARE(s1)
    bnez t1, game_pl_inv
    la t0, need_full_redraw
    li t1, 1
    sw t1, 0(t0)
    j game_pl_inv
game_pl_inv_t:                  # player blinking after a hit: count down
    addi t2, t2, -1
    sw t2, GO_INVULN(s1)
    j game_pl_draw
game_pl_hud:
    jal ui_draw_hud
    j game_pl_bar
game_pl_won:
    li a0, RES_WON
    j game_pl_ret
game_pl_dead:
    li a0, RES_DEAD
    j game_pl_ret
game_pl_restart:
    li a0, RES_RESTART
    j game_pl_ret
game_pl_quit:
    li a0, RES_QUIT
game_pl_ret:
    lw s2, 0(sp)
    lw s1, 4(sp)
    lw s0, 8(sp)
    lw ra, 12(sp)
    addi sp, sp, 16
    ret

# ---------------------------------------------------------------
# game_update_timer
#   Purpose : time_left_ms = deadline - now; tick sfx once per second in last WARN_TIME_MS
#   Inputs  : none
#   Outputs : a0 = 1 if time ran out, else 0
#   Changes : ABI
# ---------------------------------------------------------------
game_update_timer:
    addi sp, sp, -16
    sw ra, 12(sp)
    sw s0, 8(sp)
    jal core_time_ms
    la t0, deadline_ms
    lw t1, 0(t0)
    sub s0, t1, a0              # s0 = left (signed)
    bgtz s0, game_ut_ok
    la t0, time_left_ms
    sw zero, 0(t0)
    li a0, 1
    j game_ut_ret
game_ut_ok:
    la t0, time_left_ms
    sw s0, 0(t0)
    li t1, WARN_TIME_MS
    bge s0, t1, game_ut_no
    li t1, 1000
    divu t2, s0, t1             # t2 = whole seconds left
    la t0, game_last_sec
    lw t3, 0(t0)
    beq t2, t3, game_ut_no
    sw t2, 0(t0)
    li a0, SFX_TICK
    jal snd_play
game_ut_no:
    li a0, 0
game_ut_ret:
    lw s0, 8(sp)
    lw ra, 12(sp)
    addi sp, sp, 16
    ret

# ---------------------------------------------------------------
# game_load_hiscore
#   Purpose : read high_score from maze_hi.dat (errors ignored)
#   Inputs  : none
#   Outputs : none
#   Changes : a0-a2, a7, t0 (ecalls only)
# ---------------------------------------------------------------
game_load_hiscore:
    la a0, hiscore_file
    li a1, 0
    li a7, 1024
    ecall
    bltz a0, game_lh_ret
    mv t0, a0                   # t0 = fd (ecalls keep t regs)
    la a1, high_score
    li a2, 4
    li a7, 63
    ecall
    mv a0, t0
    li a7, 57
    ecall
game_lh_ret:
    ret

# ---------------------------------------------------------------
# game_save_hiscore
#   Purpose : write high_score to maze_hi.dat (errors ignored)
#   Inputs  : none
#   Outputs : none
#   Changes : a0-a2, a7, t0 (ecalls only)
# ---------------------------------------------------------------
game_save_hiscore:
    la a0, game_save_file
    li a1, 1
    li a7, 1024
    ecall
    bltz a0, game_sh_ret
    mv t0, a0
    la a1, high_score
    li a2, 4
    li a7, 64
    ecall
    mv a0, t0
    li a7, 57
    ecall
game_sh_ret:
    ret
