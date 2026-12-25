# >>>>>>>>>>>>>>>> src\constants.asm >>>>>>>>>>>>>>>>
# =====================================================================
#  constants.asm  --  SHARED CONTRACT (READ-ONLY for phases 2-5)
#  MAZE RUNNER : LUMEN  (RISC-V / RARS 1.6)
#  Only the Phase 6 integrator may change values here.
#  .eqv is textual substitution: use plain literals only.
# =====================================================================

# ---------------- hardware ----------------
.eqv DISPLAY        0x10040000      # bitmap base (heap) 32x32 words
.eqv KEY_CTRL       0xFFFF0000      # bit0 = key ready
.eqv KEY_DATA       0xFFFF0004      # ASCII of key
.eqv SCREEN_W       32
.eqv SCREEN_H       32

# ---------------- screen layout ----------------
#  rows 0..5  : HUD (row 0 blank, glyph rows 1..5)
#  row  6     : timer bar
#  rows 7..31 : maze (maze row y -> screen row y+7)
.eqv HUD_TEXT_Y     1
.eqv TIMER_ROW      6
.eqv MAZE_TOP       7

# ---------------- maze array ----------------
#  maze[] / seen[] are byte arrays, index = (y << 5) + x
#  x = 0..31 (col 31 is ALWAYS wall), y = 0..24
#  carve-able cells are at odd x 1..29 and odd y 1..23 (15 x 12 cells)
.eqv MAZE_W         32
.eqv MAZE_H         25
.eqv MAZE_CELLS     800
.eqv MAZE_SHIFT     5
.eqv MAZE_MAX_X     29              # last odd column
.eqv MAZE_MAX_Y     23              # last odd row

# cell types stored in maze[]
.eqv CELL_FLOOR     0
.eqv CELL_WALL      1
.eqv CELL_COIN      2
.eqv CELL_KEY       3
.eqv CELL_EXIT      4
.eqv CELL_CLOCK     5

# bit flags stored in seen[]
.eqv SEEN_BIT       1               # set by renderer when cell was visible
.eqv TRAIL_BIT      2               # set by actors when player walked here

# directions (index into dir_dx / dir_dy in globals.asm)
.eqv DIR_UP         0
.eqv DIR_RIGHT      1
.eqv DIR_DOWN       2
.eqv DIR_LEFT       3

# ---------------- keys (core_read_key returns LOWER-case) ----------------
.eqv KEY_W          119
.eqv KEY_A          97
.eqv KEY_S          115
.eqv KEY_D          100
.eqv KEY_P          112
.eqv KEY_M          109
.eqv KEY_F          102
.eqv KEY_R          114
.eqv KEY_Q          113
.eqv KEY_SPACE      32
.eqv KEY_ENTER      10

# ---------------- timing ----------------
.eqv FRAME_MS       30              # sleep per frame
.eqv INVULN_FRAMES  40              # blink time after a hit
.eqv FLARE_FRAMES   50              # how long a flare lights the maze
.eqv ANIM_PERIOD    4               # item animation every N frames
.eqv WARN_TIME_MS   10000           # last 10 s: ticking + blinking bar

# ---------------- rules ----------------
.eqv START_LIVES    3
.eqv MAX_LIVES      3
.eqv MAX_ENEMIES    4
.eqv NUM_LEVELS     3
.eqv CHASE_RANGE    6               # Manhattan distance where enemies chase
.eqv FLARES_PER_LVL 1

# ---------------- scoring ----------------
.eqv PTS_COIN       10
.eqv PTS_KEY        50
.eqv PTS_CLOCK      25
.eqv PTS_PER_SEC    10              # level-clear bonus per second left
.eqv PTS_PER_LIFE   100             # level-clear bonus per life left
.eqv SCORE_MAX      9999
.eqv CLOCK_BONUS_MS 10000

# ---------------- level_cfg record (7 words) ----------------
.eqv LC_TIME_MS     0
.eqv LC_FOG         4
.eqv LC_ENEMIES     8
.eqv LC_EPERIOD     12
.eqv LC_COINS       16
.eqv LC_BRAID       20
.eqv LC_CLOCKS      24
.eqv LC_SIZE        28

# ---------------- theme record (6 words) ----------------
.eqv TH_WALL        0
.eqv TH_FLOOR       4
.eqv TH_WALL_DIM    8
.eqv TH_FLOOR_DIM   12
.eqv TH_TRAIL       16
.eqv TH_ACCENT      20
.eqv TH_SIZE        24

# ---------------- fixed colours 0x00RRGGBB ----------------
.eqv C_BLACK        0x000000
.eqv C_WHITE        0xFFFFFF
.eqv C_PLAYER       0x00E5FF
.eqv C_PLAYER2      0xC8FAFF
.eqv C_ENEMY        0xFF1744
.eqv C_ENEMY2       0xD500F9
.eqv C_COIN         0xFFD600
.eqv C_COIN2        0xFFF59D
.eqv C_KEY          0xE040FB
.eqv C_KEY2         0xF8BBFF
.eqv C_CLOCK        0xFFFFFF
.eqv C_CLOCK2       0x90A4AE
.eqv C_EXIT_LOCKED  0x8D6E63
.eqv C_EXIT_DIM     0x3E2A24
.eqv C_EXIT_OPEN    0x00E676
.eqv C_EXIT_OPEN2   0xCCFFE5
.eqv C_HUD_TEXT     0xFFFFFF
.eqv C_HEART        0xFF1744
.eqv C_HEART_OFF    0x3A0A10
.eqv C_GOLD         0xFFC400
.eqv C_BAR_BG       0x1A1A1A
.eqv C_BAR_OK       0x00E676
.eqv C_BAR_WARN     0xFFEA00
.eqv C_BAR_CRIT     0xFF1744
.eqv C_FLASH_HIT    0x5A0010
.eqv C_PANEL        0x101018

# ---------------- sound effect ids (snd_play) ----------------
.eqv SFX_STEP       1
.eqv SFX_BUMP       2
.eqv SFX_COIN       3
.eqv SFX_KEY        4
.eqv SFX_LOCKED     5
.eqv SFX_CLOCK      6
.eqv SFX_HIT        7
.eqv SFX_FLARE      8
.eqv SFX_TICK       9
.eqv SFX_SELECT     10

# ---------------- jingle ids (snd_jingle, blocking) ----------------
.eqv JNG_TITLE      1
.eqv JNG_LEVEL      2
.eqv JNG_CLEAR      3
.eqv JNG_GAMEOVER   4
.eqv JNG_VICTORY    5

# ---------------- play-level result codes (game_play_level) ----------------
.eqv RES_WON        1
.eqv RES_DEAD       2
.eqv RES_RESTART    3
.eqv RES_QUIT       4

# >>>>>>>>>>>>>>>> src\globals.asm >>>>>>>>>>>>>>>>
# =====================================================================
#  globals.asm  --  SHARED GAME STATE (READ-ONLY layout for phases 2-5)
#  Every module reads/writes these through  la tX, name / lw / sw.
#  Do NOT add or move entries during phases 2-5: put private data in
#  your own module (labels prefixed with your module prefix).
#  Only the Phase 6 integrator may edit this file (tuning numbers).
# =====================================================================
.data

# ---------------- RNG ----------------
rng_state:        .word 0xACE1        # 16-bit LFSR state, never 0

# ---------------- session (survive restarts) ----------------
high_score:       .word 0
new_high:         .word 0             # 1 if last run beat the high score
muted:            .word 0             # 1 = all sound off

# ---------------- current run ----------------
score:            .word 0
lives:            .word 3
level:            .word 1             # 1..NUM_LEVELS

# ---------------- current level ----------------
cur_cfg:          .word 0             # address of level_cfg record of 'level'
cur_theme:        .word 0             # address of theme_tbl record of 'level'
fog_radius:       .word 0             # 0 = no fog
player_x:         .word 1
player_y:         .word 1
start_x:          .word 1
start_y:          .word 1
exit_x:           .word 29
exit_y:           .word 23
has_key:          .word 0
level_won:        .word 0             # set to 1 by act_player_move on exit
time_limit_ms:    .word 0
deadline_ms:      .word 0             # core_time_ms() value when time runs out
time_left_ms:     .word 0             # updated every frame by game
flares_left:      .word 0
flare_frames:     .word 0             # >0 while a flare lights the maze
invuln_frames:    .word 0             # >0 after a hit (player blinks)
frame_count:      .word 0

# ---------------- enemies ("Sentinels") ----------------
enemy_count:      .word 0
enemy_period:     .word 12            # frames between enemy steps
enemy_timer:      .word 0
enemy_x:          .word 0, 0, 0, 0    # MAX_ENEMIES entries
enemy_y:          .word 0, 0, 0, 0
enemy_dir:        .word 0, 0, 0, 0    # DIR_UP..DIR_LEFT

# ---------------- render / HUD flags ----------------
need_full_redraw: .word 1             # renderer redraws whole maze, then clears
hud_dirty:        .word 1             # ui_draw_hud redraws, then clears

# ---------------- tables ----------------
# level_cfg: one LC_SIZE (28 byte) record per level
#            time_ms  fog  enemies  period  coins  braid  clocks
level_cfg:
    .word    90000,   0,   1,       14,     8,     6,     0      # L1 GLADE
    .word    80000,   4,   2,       10,     10,    10,    1      # L2 FROST
    .word    70000,   3,   3,       7,      12,    14,    1      # L3 INFERNO

# theme_tbl: one TH_SIZE (24 byte) record per level
#            wall      floor     wall_dim  floor_dim trail     accent
theme_tbl:
    .word    0x2E7D32, 0x0B1D10, 0x143A1C, 0x050C07, 0x1E4D2B, 0x69F0AE   # GLADE
    .word    0x2962FF, 0x080E24, 0x132A66, 0x03060F, 0x1C3270, 0x82B1FF   # FROST
    .word    0xDD2C00, 0x1A0805, 0x4D1400, 0x0A0302, 0x4A1A0E, 0xFFAB40   # INFERNO

dir_dx:           .word 0, 1, 0, -1   # UP RIGHT DOWN LEFT
dir_dy:           .word -1, 0, 1, 0

lvl_name_1:       .asciz "GLADE"
lvl_name_2:       .asciz "FROST"
lvl_name_3:       .asciz "INFERNO"
hiscore_file:     .asciz "maze_hi.dat"
    .align 2
level_names:      .word lvl_name_1, lvl_name_2, lvl_name_3

# ---------------- big byte arrays (keep last) ----------------
    .align 2
maze:             .space 800          # MAZE_CELLS bytes, CELL_* values
seen:             .space 800          # SEEN_BIT | TRAIL_BIT flags

# >>>>>>>>>>>>>>>> src\main.asm >>>>>>>>>>>>>>>>
# =====================================================================
#  main.asm  --  program entry point
# =====================================================================
.text
.globl main
# ---------------------------------------------------------------
# main
#   Purpose : program entry; runs the whole game then exits
#   Inputs  : none
#   Outputs : none
#   Changes : everything (never returns normally)
# ---------------------------------------------------------------
main:
    jal  game_main
    li   a7, 10
    ecall

# >>>>>>>>>>>>>>>> src\core.asm >>>>>>>>>>>>>>>>
# =====================================================================
#  core.asm  --  low-level services: pixels, keyboard, RNG, time, sleep
#  Prefix: core_
# =====================================================================
.text

# ---------------------------------------------------------------
# core_draw_pixel
#   Purpose : write one colour unit to the bitmap display
#   Inputs  : a0 = x (0..31), a1 = y (0..31), a2 = colour 0x00RRGGBB
#   Outputs : none
#   Changes : t0, t1
# ---------------------------------------------------------------
core_draw_pixel:
    li   t0, DISPLAY
    slli t1, a1, 5              # t1 = y * 32
    add  t1, t1, a0             # t1 = y * 32 + x
    slli t1, t1, 2              # 4 bytes per pixel
    add  t0, t0, t1
    sw   a2, 0(t0)
    ret

# ---------------------------------------------------------------
# core_fill_rect
#   Purpose : fill a w x h rectangle with one colour
#   Inputs  : a0 = x, a1 = y, a2 = w, a3 = h, a4 = colour
#   Outputs : none
#   Changes : a0, a1, a2, t0, t1 (s0-s5 saved/restored on stack)
# ---------------------------------------------------------------
core_fill_rect:
    addi sp, sp, -32
    sw   ra, 0(sp)
    sw   s0, 4(sp)
    sw   s1, 8(sp)
    sw   s2, 12(sp)
    sw   s3, 16(sp)
    sw   s4, 20(sp)
    sw   s5, 24(sp)
    mv   s0, a0                 # s0 = x start
    mv   s1, a1                 # s1 = current y
    add  s2, a0, a2             # s2 = x end (exclusive)
    add  s3, a1, a3             # s3 = y end (exclusive)
    mv   s4, a4                 # s4 = colour
core_fr_row:
    bge  s1, s3, core_fr_done
    mv   s5, s0                 # s5 = current x
core_fr_col:
    bge  s5, s2, core_fr_next_row
    mv   a0, s5
    mv   a1, s1
    mv   a2, s4
    jal  core_draw_pixel
    addi s5, s5, 1
    j    core_fr_col
core_fr_next_row:
    addi s1, s1, 1
    j    core_fr_row
core_fr_done:
    lw   ra, 0(sp)
    lw   s0, 4(sp)
    lw   s1, 8(sp)
    lw   s2, 12(sp)
    lw   s3, 16(sp)
    lw   s4, 20(sp)
    lw   s5, 24(sp)
    addi sp, sp, 32
    ret

# ---------------------------------------------------------------
# core_clear_screen
#   Purpose : fill all 1024 display words with one colour
#   Inputs  : a0 = colour
#   Outputs : none
#   Changes : t0, t1
# ---------------------------------------------------------------
core_clear_screen:
    li   t0, DISPLAY
    li   t1, 4096               # 1024 words * 4 bytes
    add  t1, t0, t1             # t1 = end address
core_cs_loop:
    sw   a0, 0(t0)
    addi t0, t0, 4
    bltu t0, t1, core_cs_loop
    ret

# ---------------------------------------------------------------
# core_read_key
#   Purpose : non-blocking keyboard read (MMIO), upper -> lower case
#   Inputs  : none
#   Outputs : a0 = ASCII code of key, or 0 if no key is waiting
#   Changes : a0, t0, t1
# ---------------------------------------------------------------
core_read_key:
    li   t0, KEY_CTRL
    lw   t1, 0(t0)
    andi t1, t1, 1
    beqz t1, core_rk_none
    lw   a0, 4(t0)
    li   t0, 65                 # 'A'
    blt  a0, t0, core_rk_ret
    li   t0, 90                 # 'Z'
    bgt  a0, t0, core_rk_ret
    addi a0, a0, 32             # to lower case
core_rk_ret:
    ret
core_rk_none:
    li   a0, 0
    ret

# ---------------------------------------------------------------
# core_wait_key
#   Purpose : block until a key is pressed
#   Inputs  : none
#   Outputs : a0 = ASCII code (lower-cased)
#   Changes : a0, a7, t0, t1
# ---------------------------------------------------------------
core_wait_key:
    addi sp, sp, -16
    sw   ra, 0(sp)
core_wk_loop:
    jal  core_read_key
    bnez a0, core_wk_done
    li   a0, 10
    jal  core_sleep
    j    core_wk_loop
core_wk_done:
    lw   ra, 0(sp)
    addi sp, sp, 16
    ret

# ---------------------------------------------------------------
# core_lfsr_next   (RV32I-only: no mul/div/ecall/calls)
#   Purpose : advance the 16-bit Galois LFSR stored in rng_state
#   Inputs  : none (reads rng_state)
#   Outputs : a0 = next pseudo-random 16-bit value (also stored)
#   Changes : a0, t0, t1, t2
# ---------------------------------------------------------------
core_lfsr_next:
    la   t2, rng_state
    lw   a0, 0(t2)
    andi t0, a0, 1
    srli a0, a0, 1
    beqz t0, core_lfsr_done
    li   t1, 0xB400
    xor  a0, a0, t1
core_lfsr_done:
    sw   a0, 0(t2)
    ret

# ---------------------------------------------------------------
# core_rand
#   Purpose : random integer in [0, n)
#             The LFSR is stepped 8 times per call: one step only
#             shifts the state, so consecutive raw values are
#             strongly correlated; 8 steps mix in fresh bits.
#   Inputs  : a0 = n (n >= 1)
#   Outputs : a0 = random value 0..n-1
#   Changes : a0, t0, t1, t2
# ---------------------------------------------------------------
core_rand:
    addi sp, sp, -16
    sw   ra, 0(sp)
    sw   s0, 4(sp)
    sw   s1, 8(sp)
    mv   s0, a0
    li   s1, 8
core_rand_step:
    jal  core_lfsr_next
    addi s1, s1, -1
    bnez s1, core_rand_step
    remu a0, a0, s0
    lw   ra, 0(sp)
    lw   s0, 4(sp)
    lw   s1, 8(sp)
    addi sp, sp, 16
    ret

# ---------------------------------------------------------------
# core_seed_rng
#   Purpose : seed rng_state from the clock and frame_count
#   Inputs  : none
#   Outputs : none (writes rng_state, never 0)
#   Changes : a0, a1, a7, t0, t1
# ---------------------------------------------------------------
core_seed_rng:
    addi sp, sp, -16
    sw   ra, 0(sp)
    jal  core_time_ms
    la   t0, frame_count
    lw   t1, 0(t0)
    xor  a0, a0, t1
    li   t1, 0xFFFF
    and  a0, a0, t1
    bnez a0, core_sr_store
    li   a0, 0xACE1
core_sr_store:
    la   t0, rng_state
    sw   a0, 0(t0)
    lw   ra, 0(sp)
    addi sp, sp, 16
    ret

# ---------------------------------------------------------------
# core_time_ms
#   Purpose : current system time in milliseconds (low word)
#   Inputs  : none
#   Outputs : a0 = low 32 bits of time (ecall 30)
#   Changes : a0, a1, a7
# ---------------------------------------------------------------
core_time_ms:
    li   a7, 30
    ecall
    ret

# ---------------------------------------------------------------
# core_sleep
#   Purpose : pause execution
#   Inputs  : a0 = milliseconds
#   Outputs : none
#   Changes : a7
# ---------------------------------------------------------------
core_sleep:
    li   a7, 32
    ecall
    ret

# >>>>>>>>>>>>>>>> src\maze.asm >>>>>>>>>>>>>>>>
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

# >>>>>>>>>>>>>>>> src\render.asm >>>>>>>>>>>>>>>>
# =====================================================================
#  render.asm -- maze / fog / actor drawing + FX   (Phase 3, prefix ren_)
# =====================================================================
.data
ren_lpx:  .word -1          # last drawn player position
ren_lpy:  .word -1
ren_lex:  .word 0,0,0,0     # last drawn enemy positions
ren_ley:  .word 0,0,0,0
ren_pt:   .word 0,0,0,0     # sparkle bursts: frames left (0 = free slot)
ren_px:   .word 0,0,0,0
ren_py:   .word 0,0,0,0
ren_pc:   .word 0,0,0,0
ren_off8: .byte 0,-1, 1,0, 0,1, -1,0,  -1,-1, 1,-1, 1,1, -1,1   # orth then diag (dx,dy)
    .align 2
ren_item_n:   .word 0       # number of entries in ren_item_idx
ren_item_idx: .space 64     # maze[] index (halfword) of each item and the exit
.eqv REN_MAX_ITEMS    32         # capacity of ren_item_idx
.eqv REN_PLIFE        7          # sparkle lifetime in frames
.eqv REN_C_ENEMY_HOT  0xFF8A80   # chasing enemy flicker
.eqv REN_C_ENEMY_CALM 0x7C4DFF   # patrolling enemy pulse
.text

# ---------------------------------------------------------------
# ren_reset
#   Purpose : clear seen[], list the item cells, forget last positions,
#             request full redraw. Call it after the items are placed.
#   Inputs  : none
#   Outputs : none
#   Changes : ABI (a/t registers)
# ---------------------------------------------------------------
ren_reset:
    la   t0, seen
    li   t1, 0
    li   t2, MAZE_CELLS
ren_reset_loop:
    add  t3, t0, t1
    sb   zero, 0(t3)
    addi t1, t1, 1
    blt  t1, t2, ren_reset_loop
    # list every coin, key, clock and exit once, so that ren_frame does
    # not have to scan all 800 cells to animate them
    la   t0, maze
    li   t1, 0                     # cell index
    la   t3, ren_item_idx
    li   t4, 0                     # items found
ren_reset_scan:
    add  t5, t0, t1
    lbu  t5, 0(t5)
    li   t6, CELL_COIN
    blt  t5, t6, ren_reset_next    # floor or wall
    li   t6, REN_MAX_ITEMS
    bge  t4, t6, ren_reset_next    # list full
    sh   t1, 0(t3)
    addi t3, t3, 2
    addi t4, t4, 1
ren_reset_next:
    addi t1, t1, 1
    blt  t1, t2, ren_reset_scan
    la   t0, ren_item_n
    sw   t4, 0(t0)
    la   t0, ren_lpx
    li   t1, -1
    sw   t1, 0(t0)
    la   t0, ren_lpy
    sw   t1, 0(t0)
    la   t0, need_full_redraw
    li   t1, 1
    sw   t1, 0(t0)
    ret

# ---------------------------------------------------------------
# ren_is_visible
#   Purpose : fog / flare rule
#   Inputs  : a0 = x, a1 = y (maze coords)
#   Outputs : a0 = 1 visible, 0 hidden
#   Changes : a0, t0-t5
# ---------------------------------------------------------------
ren_is_visible:
    la   t0, fog_radius
    lw   t0, 0(t0)                 # r
    beqz t0, ren_vis_yes
    la   t1, flare_frames
    lw   t1, 0(t1)
    bgtz t1, ren_vis_yes
    la   t1, player_x
    lw   t1, 0(t1)
    sub  t1, a0, t1                # dx
    la   t2, player_y
    lw   t2, 0(t2)
    sub  t2, a1, t2                # dy
    bgez t1, ren_vis_dxp
    neg  t3, t1
    j    ren_vis_dxd
ren_vis_dxp:
    mv   t3, t1
ren_vis_dxd:
    bgez t2, ren_vis_dyp
    neg  t4, t2
    j    ren_vis_dyd
ren_vis_dyp:
    mv   t4, t2
ren_vis_dyd:
    bgt  t3, t0, ren_vis_no
    bgt  t4, t0, ren_vis_no
    mul  t3, t1, t1
    mul  t4, t2, t2
    add  t3, t3, t4                # dx*dx+dy*dy
    mul  t5, t0, t0
    add  t5, t5, t0                # r*r+r
    bgt  t3, t5, ren_vis_no
ren_vis_yes:
    li   a0, 1
    ret
ren_vis_no:
    li   a0, 0
    ret

# ---------------------------------------------------------------
# ren_draw_cell
#   Purpose : draw one maze cell with fog, 3D shading, animation and
#             actor overlays.
#             Walls : front face (floor below) 50% dark, top rim (floor
#                     above) 25% brighter, stone speckle otherwise.
#             Floor : checker tiles, shadow under walls, lantern glow
#                     around the player.
#             Fog   : outer ring of the torch is dimmed 25% (soft edge);
#                     once the key is held the exit glows through fog.
#             Enemy : calm violet while patrolling, hot red when chasing.
#   Inputs  : a0 = x, a1 = y (maze coords)
#   Outputs : none
#   Changes : ABI (a/t registers); sets SEEN_BIT in seen[]
# ---------------------------------------------------------------
ren_draw_cell:
    addi sp, sp, -48
    sw   ra, 0(sp)
    sw   s0, 4(sp)
    sw   s1, 8(sp)
    sw   s2, 12(sp)
    sw   s3, 16(sp)
    sw   s4, 20(sp)
    sw   s5, 24(sp)
    sw   s6, 28(sp)
    sw   s7, 32(sp)
    mv   s0, a0                    # x
    mv   s1, a1                    # y
    slli s3, s1, MAZE_SHIFT
    add  s3, s3, s0                # idx
    la   t0, maze
    add  t0, t0, s3
    lbu  s6, 0(t0)                 # cell type
    la   t0, seen
    add  s4, t0, s3                # &seen[idx]
    lbu  s7, 0(s4)                 # seen flags
    la   t0, cur_theme
    lw   s5, 0(t0)                 # theme address
    mv   a0, s0
    mv   a1, s1
    jal  ren_is_visible
    beqz a0, ren_dc_hidden
    # ---- visible: no calls from here until core_draw_pixel ----
    ori  t0, s7, SEEN_BIT
    sb   t0, 0(s4)
    la   t0, player_x
    lw   t0, 0(t0)
    sub  a3, s0, t0                # a3 = |dx| to player
    bgez a3, ren_dc_ax
    neg  a3, a3
ren_dc_ax:
    la   t0, player_y
    lw   t0, 0(t0)
    sub  a4, s1, t0                # a4 = |dy| to player
    bgez a4, ren_dc_ay
    neg  a4, a4
ren_dc_ay:
    la   t0, frame_count
    lw   a5, 0(t0)                 # a5 = frame_count
    srli t2, a5, 2                 # t2 = animation phase
    li   t3, CELL_WALL
    beq  s6, t3, ren_dc_wall
    li   t3, CELL_COIN
    beq  s6, t3, ren_dc_coin
    li   t3, CELL_KEY
    beq  s6, t3, ren_dc_key
    li   t3, CELL_CLOCK
    beq  s6, t3, ren_dc_clock
    li   t3, CELL_EXIT
    beq  s6, t3, ren_dc_exit
    # ---------- floor ----------
    lw   s2, TH_FLOOR(s5)
    andi t3, s7, TRAIL_BIT
    beqz t3, ren_dc_fchk
    lw   s2, TH_TRAIL(s5)
ren_dc_fchk:
    add  t0, s0, s1                # checker tiles: odd tiles +1/16
    andi t0, t0, 1
    beqz t0, ren_dc_fsh
    not  t0, s2
    srli t0, t0, 4
    li   t1, 0x0F0F0F
    and  t0, t0, t1
    add  s2, s2, t0
ren_dc_fsh:
    beqz s1, ren_dc_fglow          # shadow cast by the wall above
    la   t1, maze
    add  t1, t1, s3
    lbu  t0, -32(t1)
    li   t1, CELL_WALL
    bne  t0, t1, ren_dc_fglow
    srli t0, s2, 1                 # 50% shadow
    li   t1, 0x7F7F7F
    and  s2, t0, t1
ren_dc_fglow:
    li   t0, 1                     # lantern glow next to the player
    bgt  a3, t0, ren_dc_env
    bgt  a4, t0, ren_dc_env
    not  t0, s2
    srli t0, t0, 3
    li   t1, 0x1F1F1F
    and  t0, t0, t1
    add  s2, s2, t0
    j    ren_dc_env
    # ---------- wall ----------
ren_dc_wall:
    lw   s2, TH_WALL(s5)
    li   t0, 24
    bge  s1, t0, ren_dc_wtop       # bottom row has no cell below
    la   t1, maze
    add  t1, t1, s3
    lbu  t0, 32(t1)                # cell below
    li   t1, CELL_WALL
    beq  t0, t1, ren_dc_wtop
    srli t0, s2, 2                 # front face: 75% brightness
    li   t1, 0x3F3F3F
    and  t0, t0, t1
    sub  s2, s2, t0
    j    ren_dc_env
ren_dc_wtop:
    beqz s1, ren_dc_wtex
    la   t1, maze
    add  t1, t1, s3
    lbu  t0, -32(t1)               # cell above
    li   t1, CELL_WALL
    beq  t0, t1, ren_dc_wtex
    not  t0, s2                    # top rim: 25% toward white
    srli t0, t0, 2
    li   t1, 0x3F3F3F
    and  t0, t0, t1
    add  s2, s2, t0
    j    ren_dc_env
ren_dc_wtex:
    slli t0, s1, 1                 # stone speckle where (x+3y)%8 == 0
    add  t0, t0, s1
    add  t0, t0, s0
    andi t0, t0, 7
    bnez t0, ren_dc_env
    srli t0, s2, 3
    li   t1, 0x1F1F1F
    and  t0, t0, t1
    sub  s2, s2, t0
    j    ren_dc_env
    # ---------- items ----------
ren_dc_coin:
    add  t3, t2, s0
    add  t3, t3, s1
    andi t3, t3, 1
    li   s2, C_COIN
    beqz t3, ren_dc_env
    li   s2, C_COIN2
    j    ren_dc_env
ren_dc_key:
    andi t3, t2, 1
    li   s2, C_KEY
    beqz t3, ren_dc_env
    li   s2, C_KEY2
    j    ren_dc_env
ren_dc_clock:
    andi t3, t2, 1
    li   s2, C_CLOCK
    beqz t3, ren_dc_env
    li   s2, C_CLOCK2
    j    ren_dc_env
ren_dc_exit:
    la   t3, has_key
    lw   t3, 0(t3)
    li   s2, C_EXIT_LOCKED
    beqz t3, ren_dc_env
    andi t3, t2, 1
    li   s2, C_EXIT_OPEN
    beqz t3, ren_dc_env
    li   s2, C_EXIT_OPEN2
    # ---------- soft torch edge ----------
ren_dc_env:
    la   t0, fog_radius
    lw   t0, 0(t0)
    blez t0, ren_dc_overlay
    la   t1, flare_frames
    lw   t1, 0(t1)
    bgtz t1, ren_dc_overlay
    mul  t1, a3, a3
    mul  t3, a4, a4
    add  t1, t1, t3                # d2
    mul  t3, t0, t0
    sub  t3, t3, t0                # r*r - r
    ble  t1, t3, ren_dc_overlay
    srli t0, s2, 2                 # outer ring: 75%
    li   t1, 0x3F3F3F
    and  t0, t0, t1
    sub  s2, s2, t0
ren_dc_overlay:
    # ---- enemy overlay ----
    la   t0, enemy_count
    lw   t4, 0(t0)
    la   t5, enemy_x
    la   t6, enemy_y
    li   t3, 0
ren_dc_eloop:
    bge  t3, t4, ren_dc_player
    lw   t0, 0(t5)
    bne  t0, s0, ren_dc_enext
    lw   t0, 0(t6)
    bne  t0, s1, ren_dc_enext
    add  t0, a3, a4                # Manhattan distance to player
    li   t1, CHASE_RANGE
    bgt  t0, t1, ren_dc_ecalm
    srli t0, a5, 1                 # chasing: fast red flicker
    andi t0, t0, 1
    li   s2, C_ENEMY
    beqz t0, ren_dc_player
    li   s2, REN_C_ENEMY_HOT
    j    ren_dc_player
ren_dc_ecalm:
    srli t0, a5, 2                 # patrolling: slow violet pulse
    andi t0, t0, 1
    li   s2, C_ENEMY2
    beqz t0, ren_dc_player
    li   s2, REN_C_ENEMY_CALM
    j    ren_dc_player
ren_dc_enext:
    addi t3, t3, 1
    addi t5, t5, 4
    addi t6, t6, 4
    j    ren_dc_eloop
ren_dc_player:
    bnez a3, ren_dc_draw           # player is at distance 0
    bnez a4, ren_dc_draw
    la   t0, invuln_frames
    lw   t0, 0(t0)
    blez t0, ren_dc_pcol
    srli t2, a5, 1
    andi t2, t2, 1
    bnez t2, ren_dc_draw           # blink off: keep colour
ren_dc_pcol:
    srli t2, a5, 3
    andi t2, t2, 1
    li   s2, C_PLAYER
    beqz t2, ren_dc_draw
    li   s2, C_PLAYER2
    j    ren_dc_draw
    # ---------- not visible ----------
ren_dc_hidden:
    li   t0, CELL_EXIT             # exit beacon: glows through fog once the key is held
    bne  s6, t0, ren_dc_hnorm
    la   t0, has_key
    lw   t0, 0(t0)
    beqz t0, ren_dc_hnorm
    la   t0, frame_count
    lw   t0, 0(t0)
    srli t0, t0, 2
    andi t0, t0, 1
    li   s2, C_EXIT_OPEN
    beqz t0, ren_dc_draw
    li   s2, C_EXIT_OPEN2
    j    ren_dc_draw
ren_dc_hnorm:
    andi t0, s7, SEEN_BIT
    li   s2, C_BLACK
    beqz t0, ren_dc_draw
    li   t0, CELL_WALL
    bne  s6, t0, ren_dc_h2
    lw   s2, TH_WALL_DIM(s5)
    li   t0, 24                    # remembered wall keeps its 3D face
    bge  s1, t0, ren_dc_draw
    la   t1, maze
    add  t1, t1, s3
    lbu  t0, 32(t1)
    li   t1, CELL_WALL
    beq  t0, t1, ren_dc_draw
    srli s2, s2, 1
    li   t0, 0x7F7F7F
    and  s2, s2, t0
    j    ren_dc_draw
ren_dc_h2:
    li   t0, CELL_EXIT
    bne  s6, t0, ren_dc_h3
    li   s2, C_EXIT_DIM
    j    ren_dc_draw
ren_dc_h3:
    lw   s2, TH_FLOOR_DIM(s5)
ren_dc_draw:
    mv   a0, s0
    addi a1, s1, MAZE_TOP
    mv   a2, s2
    jal  core_draw_pixel
    lw   ra, 0(sp)
    lw   s0, 4(sp)
    lw   s1, 8(sp)
    lw   s2, 12(sp)
    lw   s3, 16(sp)
    lw   s4, 20(sp)
    lw   s5, 24(sp)
    lw   s6, 28(sp)
    lw   s7, 32(sp)
    addi sp, sp, 48
    ret

# ---------------------------------------------------------------
# ren_full
#   Purpose : draw all 800 cells
#   Inputs  : none
#   Outputs : none
#   Changes : ABI
# ---------------------------------------------------------------
ren_full:
    addi sp, sp, -16
    sw   ra, 0(sp)
    sw   s0, 4(sp)
    li   s0, 0
ren_full_loop:
    andi a0, s0, 31
    srli a1, s0, 5
    jal  ren_draw_cell
    addi s0, s0, 1
    li   t0, MAZE_CELLS
    blt  s0, t0, ren_full_loop
    lw   ra, 0(sp)
    lw   s0, 4(sp)
    addi sp, sp, 16
    ret

# ---------------------------------------------------------------
# ren_window   (private)
#   Purpose : draw every cell with |dx|<=R and |dy|<=R, clamped to maze
#   Inputs  : a0 = cx, a1 = cy, a2 = R
#   Outputs : none
#   Changes : ABI
# ---------------------------------------------------------------
ren_window:
    addi sp, sp, -32
    sw   ra, 0(sp)
    sw   s0, 4(sp)
    sw   s1, 8(sp)
    sw   s2, 12(sp)
    sw   s3, 16(sp)
    sw   s4, 20(sp)
    sub  s2, a0, a2                # x0
    bgez s2, ren_win_x0
    li   s2, 0
ren_win_x0:
    add  s3, a0, a2                # x1
    li   t0, 31
    ble  s3, t0, ren_win_x1
    li   s3, 31
ren_win_x1:
    sub  s1, a1, a2                # y (loop var, starts at y0)
    bgez s1, ren_win_y0
    li   s1, 0
ren_win_y0:
    add  s4, a1, a2                # y1
    li   t0, 24
    ble  s4, t0, ren_win_y1
    li   s4, 24
ren_win_y1:
ren_win_row:
    bgt  s1, s4, ren_win_done
    mv   s0, s2
ren_win_col:
    bgt  s0, s3, ren_win_nexty
    mv   a0, s0
    mv   a1, s1
    jal  ren_draw_cell
    addi s0, s0, 1
    j    ren_win_col
ren_win_nexty:
    addi s1, s1, 1
    j    ren_win_row
ren_win_done:
    lw   ra, 0(sp)
    lw   s0, 4(sp)
    lw   s1, 8(sp)
    lw   s2, 12(sp)
    lw   s3, 16(sp)
    lw   s4, 20(sp)
    addi sp, sp, 32
    ret

# ---------------------------------------------------------------
# ren_save_pos   (private)
#   Purpose : remember player and enemy positions
#   Inputs  : none
#   Outputs : none
#   Changes : t0-t6
# ---------------------------------------------------------------
ren_save_pos:
    la   t0, player_x
    lw   t0, 0(t0)
    la   t1, ren_lpx
    sw   t0, 0(t1)
    la   t0, player_y
    lw   t0, 0(t0)
    la   t1, ren_lpy
    sw   t0, 0(t1)
    la   t0, enemy_count
    lw   t0, 0(t0)
    la   t1, enemy_x
    la   t2, enemy_y
    la   t3, ren_lex
    la   t4, ren_ley
ren_sp_loop:
    blez t0, ren_sp_done
    lw   t5, 0(t1)
    sw   t5, 0(t3)
    lw   t5, 0(t2)
    sw   t5, 0(t4)
    addi t0, t0, -1
    addi t1, t1, 4
    addi t2, t2, 4
    addi t3, t3, 4
    addi t4, t4, 4
    j    ren_sp_loop
ren_sp_done:
    ret

# ---------------------------------------------------------------
# ren_frame
#   Purpose : incremental per-frame redraw
#   Inputs  : none (reads globals)
#   Outputs : none
#   Changes : ABI
# ---------------------------------------------------------------
ren_frame:
    addi sp, sp, -16
    sw   ra, 0(sp)
    sw   s0, 4(sp)
    sw   s1, 8(sp)
    la   t0, need_full_redraw
    lw   t1, 0(t0)
    beqz t1, ren_fr_inc
    sw   zero, 0(t0)
    jal  ren_full
    jal  ren_save_pos
    j    ren_fr_exit
ren_fr_inc:
    li   s1, 1                     # R
    la   t0, fog_radius
    lw   t0, 0(t0)
    blez t0, ren_fr_gotR
    la   t1, flare_frames
    lw   t1, 0(t1)
    bgtz t1, ren_fr_gotR
    addi s1, t0, 1
ren_fr_gotR:
    la   t0, player_x
    lw   a0, 0(t0)
    la   t0, player_y
    lw   a1, 0(t0)
    la   t0, ren_lpx
    lw   t2, 0(t0)
    la   t0, ren_lpy
    lw   t3, 0(t0)
    bne  a0, t2, ren_fr_moved
    bne  a1, t3, ren_fr_moved
    jal  ren_draw_cell             # pulse / blink
    j    ren_fr_enemies
ren_fr_moved:
    mv   s0, a0                    # keep new x
    mv   a0, t2
    mv   a1, t3
    mv   a2, s1
    la   t0, player_y
    lw   t4, 0(t0)
    addi sp, sp, -16
    sw   t4, 0(sp)                 # save new y
    jal  ren_window                # old position
    lw   a1, 0(sp)
    addi sp, sp, 16
    mv   a0, s0
    mv   a2, s1
    jal  ren_window                # new position
ren_fr_enemies:
    li   s0, 0
ren_fr_eloop:
    la   t0, enemy_count
    lw   t0, 0(t0)
    bge  s0, t0, ren_fr_anim
    slli t1, s0, 2
    la   t2, ren_lex
    add  t2, t2, t1
    lw   a0, 0(t2)
    la   t2, ren_ley
    add  t2, t2, t1
    lw   a1, 0(t2)
    jal  ren_draw_cell             # erase old
    slli t1, s0, 2
    la   t2, enemy_x
    add  t2, t2, t1
    lw   a0, 0(t2)
    la   t2, enemy_y
    add  t2, t2, t1
    lw   a1, 0(t2)
    jal  ren_draw_cell             # draw new
    addi s0, s0, 1
    j    ren_fr_eloop
ren_fr_anim:
    la   t0, frame_count
    lw   t0, 0(t0)
    andi t0, t0, 3                  # ANIM_PERIOD-1 (ANIM_PERIOD = 4)
    bnez t0, ren_fr_save
    la   t0, ren_item_n
    lw   s1, 0(t0)                  # items left (R is not needed any more)
    la   s0, ren_item_idx           # list pointer
    blez s1, ren_fr_save
ren_fr_aloop:
    lhu  a0, 0(s0)                  # cell index
    la   t1, maze
    addi s0, s0, 2
    add  t1, t1, a0
    lbu  t1, 0(t1)
    addi s1, s1, -1
    li   t2, CELL_COIN
    blt  t1, t2, ren_fr_anext       # already picked up
    srli a1, a0, 5
    andi a0, a0, 31
    jal  ren_draw_cell
ren_fr_anext:
    bnez s1, ren_fr_aloop
ren_fr_save:
    jal  ren_save_pos
ren_fr_exit:
    jal  ren_particles             # sparkles drawn last, on top
    lw   ra, 0(sp)
    lw   s0, 4(sp)
    lw   s1, 8(sp)
    addi sp, sp, 16
    ret

# ---------------------------------------------------------------
# ren_flash
#   Purpose : fill maze area with a colour, 70 ms, then force redraw
#   Inputs  : a0 = colour
#   Outputs : none
#   Changes : ABI
# ---------------------------------------------------------------
ren_flash:
    addi sp, sp, -16
    sw   ra, 0(sp)
    mv   a4, a0
    li   a0, 0
    li   a1, MAZE_TOP
    li   a2, 32
    li   a3, 25
    jal  core_fill_rect
    li   a0, 70
    jal  core_sleep
    la   t0, need_full_redraw
    li   t1, 1
    sw   t1, 0(t0)
    lw   ra, 0(sp)
    addi sp, sp, 16
    ret

# ---------------------------------------------------------------
# ren_wipe
#   Purpose : shutter wipe over the whole screen (~200 ms)
#   Inputs  : a0 = colour
#   Outputs : none
#   Changes : ABI
# ---------------------------------------------------------------
ren_wipe:
    addi sp, sp, -16
    sw   ra, 0(sp)
    sw   s0, 4(sp)
    sw   s1, 8(sp)
    mv   s1, a0
    li   s0, 0
ren_wipe_loop:
    li   a0, 0
    mv   a1, s0
    li   a2, 32
    li   a3, 1
    mv   a4, s1
    jal  core_fill_rect
    li   a0, 0
    li   a1, 31
    sub  a1, a1, s0
    li   a2, 32
    li   a3, 1
    mv   a4, s1
    jal  core_fill_rect
    li   a0, 12
    jal  core_sleep
    addi s0, s0, 1
    li   t0, 16
    blt  s0, t0, ren_wipe_loop
    lw   ra, 0(sp)
    lw   s0, 4(sp)
    lw   s1, 8(sp)
    addi sp, sp, 16
    ret

# ---------------------------------------------------------------
# ren_burst
#   Purpose : start a sparkle burst (pickup / hit effect) at a cell.
#             Uses a free particle slot (slot 0 if all are busy).
#   Inputs  : a0 = x, a1 = y (maze coords), a2 = colour
#   Outputs : none
#   Changes : t0-t3
# ---------------------------------------------------------------
ren_burst:
    la   t0, ren_pt
    li   t1, 0                     # slot index
ren_bu_find:
    li   t2, 4
    bge  t1, t2, ren_bu_slot0
    slli t2, t1, 2
    add  t3, t0, t2
    lw   t3, 0(t3)
    beqz t3, ren_bu_use
    addi t1, t1, 1
    j    ren_bu_find
ren_bu_slot0:
    li   t1, 0
ren_bu_use:
    slli t2, t1, 2
    add  t3, t0, t2
    li   t1, REN_PLIFE
    sw   t1, 0(t3)
    la   t3, ren_px
    add  t3, t3, t2
    sw   a0, 0(t3)
    la   t3, ren_py
    add  t3, t3, t2
    sw   a1, 0(t3)
    la   t3, ren_pc
    add  t3, t3, t2
    sw   a2, 0(t3)
    ret

# ---------------------------------------------------------------
# ren_particles   (private, called at the end of ren_frame)
#   Purpose : animate sparkle bursts: erase the 8 neighbours, then
#             draw a "+" in the burst colour (young) or an "x" in
#             white (old). Slot is freed when its timer reaches 0.
#   Inputs  : none (ren_pt/px/py/pc)
#   Outputs : none
#   Changes : ABI (s0-s5 saved on stack)
# ---------------------------------------------------------------
ren_particles:
    addi sp, sp, -32
    sw   ra, 0(sp)
    sw   s0, 4(sp)
    sw   s1, 8(sp)
    sw   s2, 12(sp)
    sw   s3, 16(sp)
    sw   s4, 20(sp)
    sw   s5, 24(sp)
    li   s0, 0                     # slot
ren_pa_slot:
    li   t0, 4
    bge  s0, t0, ren_pa_done
    slli t1, s0, 2
    la   t0, ren_pt
    add  t0, t0, t1
    lw   s2, 0(t0)                 # frames left
    beqz s2, ren_pa_next
    la   t0, ren_px
    add  t0, t0, t1
    lw   s3, 0(t0)                 # burst x
    la   t0, ren_py
    add  t0, t0, t1
    lw   s4, 0(t0)                 # burst y
    la   t0, ren_pc
    add  t0, t0, t1
    lw   s5, 0(t0)                 # colour
    # ---- erase previous sparkle: redraw 8 neighbours ----
    li   s1, 0
ren_pa_erase:
    jal  ren_pa_nb                 # a0,a1 = neighbour s1, a2 = 1 if in bounds
    beqz a2, ren_pa_enext
    jal  ren_draw_cell
ren_pa_enext:
    addi s1, s1, 1
    li   t0, 8
    blt  s1, t0, ren_pa_erase
    # ---- age ----
    addi s2, s2, -1
    slli t1, s0, 2
    la   t0, ren_pt
    add  t0, t0, t1
    sw   s2, 0(t0)
    beqz s2, ren_pa_next
    # ---- draw: young = "+" in colour, old = "x" in white ----
    li   s1, 0                     # orthogonal offsets 0..3
    li   t0, 4
    bge  s2, t0, ren_pa_draw
    li   s1, 4                     # diagonal offsets 4..7
    li   s5, C_WHITE
ren_pa_draw:
    jal  ren_pa_nb
    beqz a2, ren_pa_dnext
    addi a1, a1, MAZE_TOP
    mv   a2, s5
    jal  core_draw_pixel
ren_pa_dnext:
    addi s1, s1, 1
    andi t0, s1, 3
    bnez t0, ren_pa_draw
ren_pa_next:
    addi s0, s0, 1
    j    ren_pa_slot
ren_pa_done:
    lw   ra, 0(sp)
    lw   s0, 4(sp)
    lw   s1, 8(sp)
    lw   s2, 12(sp)
    lw   s3, 16(sp)
    lw   s4, 20(sp)
    lw   s5, 24(sp)
    addi sp, sp, 32
    ret

# ---------------------------------------------------------------
# ren_pa_nb   (private leaf)
#   Purpose : neighbour k of the current burst cell
#   Inputs  : s1 = k (0..7), s3 = x, s4 = y
#   Outputs : a0 = nx, a1 = ny, a2 = 1 if inside the maze, else 0
#   Changes : a0-a2, t0, t1
# ---------------------------------------------------------------
ren_pa_nb:
    la   t0, ren_off8
    slli t1, s1, 1
    add  t0, t0, t1
    lb   t1, 0(t0)
    add  a0, s3, t1
    lb   t1, 1(t0)
    add  a1, s4, t1
    li   a2, 0
    li   t0, 32
    bgeu a0, t0, ren_pa_nb_out     # unsigned: catches negatives too
    li   t0, 25
    bgeu a1, t0, ren_pa_nb_out
    li   a2, 1
ren_pa_nb_out:
    ret

# ---------------------------------------------------------------
# ren_build_in
#   Purpose : level-start reveal: draws the maze with a diagonal
#             sweep (cells with x+y = s for s = 0..55), 8 ms per step
#   Inputs  : none
#   Outputs : none
#   Changes : ABI (s0, s1 saved on stack)
# ---------------------------------------------------------------
ren_build_in:
    addi sp, sp, -16
    sw   ra, 0(sp)
    sw   s0, 4(sp)
    sw   s1, 8(sp)
    li   s0, 0                     # s = x + y
ren_bi_diag:
    li   s1, 0                     # y
ren_bi_row:
    sub  a0, s0, s1                # x = s - y
    bltz a0, ren_bi_next
    li   t0, 31
    bgt  a0, t0, ren_bi_next
    mv   a1, s1
    jal  ren_draw_cell
ren_bi_next:
    addi s1, s1, 1
    li   t0, 25
    blt  s1, t0, ren_bi_row
    li   a0, 8
    jal  core_sleep
    addi s0, s0, 1
    li   t0, 56
    blt  s0, t0, ren_bi_diag
    jal  ren_save_pos
    lw   ra, 0(sp)
    lw   s0, 4(sp)
    lw   s1, 8(sp)
    addi sp, sp, 16
    ret

# >>>>>>>>>>>>>>>> src\actors.asm >>>>>>>>>>>>>>>>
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

# >>>>>>>>>>>>>>>> src\game.asm >>>>>>>>>>>>>>>>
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

# >>>>>>>>>>>>>>>> src\ui.asm >>>>>>>>>>>>>>>>
# =====================================================================
#  ui.asm  --  Phase 5A : pixel font, HUD, timer bar and all screens
#  Prefix: ui_      Calls: core_*, snd_jingle, snd_play, snd_toggle_mute
# =====================================================================
.data
# 3x5 glyphs for ASCII 32..90 (index = ch - 32). Bit 14 = top-left pixel.
    .align 1
ui_font:
    .half 0x0000, 0x2482, 0x0000, 0x0000, 0x0000, 0x0000, 0x0000, 0x0000
    .half 0x0000, 0x0000, 0x0000, 0x0000, 0x0000, 0x01C0, 0x0000, 0x0000
    .half 0x7B6F, 0x2C97, 0x73E7, 0x73CF, 0x5BC9, 0x79CF, 0x79EF, 0x7292
    .half 0x7BEF, 0x7BCF, 0x0410, 0x0000, 0x0000, 0x0000, 0x0000, 0x0000
    .half 0x0000, 0x2BED, 0x6BAE, 0x3923, 0x6B6E, 0x79A7, 0x79A4, 0x396B
    .half 0x5BED, 0x7497, 0x126A, 0x5BAD, 0x4927, 0x5FED, 0x6B6D, 0x2B6A
    .half 0x6BA4, 0x2B73, 0x6BAD, 0x388E, 0x7492, 0x5B6F, 0x5B6A, 0x5BFD
    .half 0x5AAD, 0x5A92, 0x72A7

    .align 2
ui_numbuf:   .space 4
ui_rainbow:  .word C_PLAYER, C_KEY, C_COIN, C_EXIT_OPEN
ui_tail:     .word C_PLAYER, 0x00B5C8, 0x008090, 0x005060, 0x003038, 0x001A1E, 0x000000
ui_fw_x:     .word 0, 0, 0
ui_fw_y:     .word 0, 0, 0
ui_fw_c:     .word 0, 0, 0
ui_fw_r:     .word 0, 0, 0
# ring offsets (dx,dy multipliers): axes then diagonals
ui_ring_sgn: .byte 1,0, -1,0, 0,1, 0,-1, 1,1, -1,-1, 1,-1, -1,1

ui_s_maze:   .asciz "MAZE"
ui_s_runner: .asciz "RUNNER"
ui_s_lumen:  .asciz "LUMEN"
ui_s_space:  .asciz "SPACE"
ui_s_wasd:   .asciz "WASD"
ui_s_flare:  .asciz "F:FLARE"
ui_s_pause:  .asciz "P:PAUSE"
ui_s_mute:   .asciz "M:MUTE"
ui_s_hi:     .asciz "HI"
ui_s_level:  .asciz "LEVEL"
ui_s_fog:    .asciz "FOG"
ui_s_clear:  .asciz "CLEAR!"
ui_s_time:   .asciz "TIME"
ui_s_life:   .asciz "LIFE"
ui_s_pts:    .asciz "PTS"
ui_s_game:   .asciz "GAME"
ui_s_over:   .asciz "OVER"
ui_s_retry:  .asciz "R:RETRY"
ui_s_newhi:  .asciz "NEW HI!"
ui_s_you:    .asciz "YOU"
ui_s_win:    .asciz "WIN!"
ui_s_pausep: .asciz "PAUSE"

.text
# ---------------------------------------------------------------
# ui_glyph
#   Purpose : 15-bit glyph mask for an ASCII char (lower case -> upper)
#   Inputs  : a0 = ASCII
#   Outputs : a0 = mask (0 if unsupported)
#   Changes : a0, t0
# ---------------------------------------------------------------
ui_glyph:
    li   t0, 97
    blt  a0, t0, ui_glyph_idx
    li   t0, 122
    bgt  a0, t0, ui_glyph_idx
    addi a0, a0, -32            # lower -> upper
ui_glyph_idx:
    addi a0, a0, -32
    bltz a0, ui_glyph_zero
    li   t0, 58
    bgt  a0, t0, ui_glyph_zero
    slli a0, a0, 1
    la   t0, ui_font
    add  t0, t0, a0
    lhu  a0, 0(t0)
    ret
ui_glyph_zero:
    li   a0, 0
    ret

# ---------------------------------------------------------------
# ui_draw_char
#   Purpose : draw one 3x5 glyph, transparent background
#   Inputs  : a0 = ASCII, a1 = x, a2 = y, a3 = colour
#   Outputs : none
#   Changes : ABI (a/t registers)
# ---------------------------------------------------------------
ui_draw_char:
    addi sp, sp, -32
    sw   ra, 28(sp)
    sw   s0, 24(sp)
    sw   s1, 20(sp)
    sw   s2, 16(sp)
    sw   s3, 12(sp)
    sw   s4, 8(sp)
    sw   s5, 4(sp)
    sw   s6, 0(sp)
    mv   s1, a1
    mv   s2, a2
    mv   s3, a3
    jal  ui_glyph
    mv   s0, a0                 # mask
    li   s4, 0                  # row
    li   s6, 14                 # bit index
ui_dc_row:
    li   s5, 0                  # col
ui_dc_col:
    srl  t0, s0, s6
    andi t0, t0, 1
    beqz t0, ui_dc_skip
    add  a0, s1, s5
    add  a1, s2, s4
    mv   a2, s3
    jal  core_draw_pixel
ui_dc_skip:
    addi s6, s6, -1
    addi s5, s5, 1
    li   t0, 3
    blt  s5, t0, ui_dc_col
    addi s4, s4, 1
    li   t0, 5
    blt  s4, t0, ui_dc_row
    lw   ra, 28(sp)
    lw   s0, 24(sp)
    lw   s1, 20(sp)
    lw   s2, 16(sp)
    lw   s3, 12(sp)
    lw   s4, 8(sp)
    lw   s5, 4(sp)
    lw   s6, 0(sp)
    addi sp, sp, 32
    ret

# ---------------------------------------------------------------
# ui_draw_char2x
#   Purpose : draw one glyph at 2x size (6x10)
#   Inputs  : a0 = ASCII, a1 = x, a2 = y, a3 = colour
#   Outputs : none
#   Changes : ABI (a/t registers)
# ---------------------------------------------------------------
ui_draw_char2x:
    addi sp, sp, -32
    sw   ra, 28(sp)
    sw   s0, 24(sp)
    sw   s1, 20(sp)
    sw   s2, 16(sp)
    sw   s3, 12(sp)
    sw   s4, 8(sp)
    sw   s5, 4(sp)
    sw   s6, 0(sp)
    mv   s1, a1
    mv   s2, a2
    mv   s3, a3
    jal  ui_glyph
    mv   s0, a0
    li   s4, 0
    li   s6, 14
ui_d2_row:
    li   s5, 0
ui_d2_col:
    srl  t0, s0, s6
    andi t0, t0, 1
    beqz t0, ui_d2_skip
    slli t1, s5, 1
    add  a0, s1, t1
    slli t1, s4, 1
    add  a1, s2, t1
    li   a2, 2
    li   a3, 2
    mv   a4, s3
    jal  core_fill_rect
ui_d2_skip:
    addi s6, s6, -1
    addi s5, s5, 1
    li   t0, 3
    blt  s5, t0, ui_d2_col
    addi s4, s4, 1
    li   t0, 5
    blt  s4, t0, ui_d2_row
    lw   ra, 28(sp)
    lw   s0, 24(sp)
    lw   s1, 20(sp)
    lw   s2, 16(sp)
    lw   s3, 12(sp)
    lw   s4, 8(sp)
    lw   s5, 4(sp)
    lw   s6, 0(sp)
    addi sp, sp, 32
    ret

# ---------------------------------------------------------------
# ui_draw_text
#   Purpose : draw an .asciz string, 4 px advance
#   Inputs  : a0 = string address, a1 = x, a2 = y, a3 = colour
#   Outputs : none
#   Changes : ABI (a/t registers)
# ---------------------------------------------------------------
ui_draw_text:
    addi sp, sp, -32
    sw   ra, 28(sp)
    sw   s0, 24(sp)
    sw   s1, 20(sp)
    sw   s2, 16(sp)
    sw   s3, 12(sp)
    mv   s0, a0
    mv   s1, a1
    mv   s2, a2
    mv   s3, a3
ui_dt_loop:
    lbu  a0, 0(s0)
    beqz a0, ui_dt_done
    mv   a1, s1
    mv   a2, s2
    mv   a3, s3
    jal  ui_draw_char
    addi s1, s1, 4
    addi s0, s0, 1
    j    ui_dt_loop
ui_dt_done:
    lw   ra, 28(sp)
    lw   s0, 24(sp)
    lw   s1, 20(sp)
    lw   s2, 16(sp)
    lw   s3, 12(sp)
    addi sp, sp, 32
    ret

# ---------------------------------------------------------------
# ui_draw_text2x
#   Purpose : draw an .asciz string at 2x size, 7 px advance
#   Inputs  : a0 = string address, a1 = x, a2 = y, a3 = colour
#   Outputs : none
#   Changes : ABI (a/t registers)
# ---------------------------------------------------------------
ui_draw_text2x:
    addi sp, sp, -32
    sw   ra, 28(sp)
    sw   s0, 24(sp)
    sw   s1, 20(sp)
    sw   s2, 16(sp)
    sw   s3, 12(sp)
    mv   s0, a0
    mv   s1, a1
    mv   s2, a2
    mv   s3, a3
ui_d2t_loop:
    lbu  a0, 0(s0)
    beqz a0, ui_d2t_done
    mv   a1, s1
    mv   a2, s2
    mv   a3, s3
    jal  ui_draw_char2x
    addi s1, s1, 7
    addi s0, s0, 1
    j    ui_d2t_loop
ui_d2t_done:
    lw   ra, 28(sp)
    lw   s0, 24(sp)
    lw   s1, 20(sp)
    lw   s2, 16(sp)
    lw   s3, 12(sp)
    addi sp, sp, 32
    ret

# ---------------------------------------------------------------
# ui_num_to_digits   (RV32I only: no mul/div/ecall, no calls)
#   Purpose : split 0..9999 into 4 decimal digits by repeated subtraction
#   Inputs  : a0 = value, a1 = address of 4-byte buffer
#   Outputs : buffer = thousands, hundreds, tens, units (0..9 each)
#   Note    : loops unrolled 9 times (a digit is at most 9), so there is no
#             jump back after each subtraction (Part 3)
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
# ui_draw_number
#   Purpose : draw a 4-digit zero-padded number on a black 15x5 box
#   Inputs  : a0 = value (clamped 0..9999), a1 = x, a2 = y, a3 = colour
#   Outputs : none
#   Changes : ABI (a/t registers)
# ---------------------------------------------------------------
ui_draw_number:
    addi sp, sp, -32
    sw   ra, 28(sp)
    sw   s0, 24(sp)
    sw   s1, 20(sp)
    sw   s2, 16(sp)
    sw   s3, 12(sp)
    sw   s4, 8(sp)
    mv   s0, a0
    mv   s1, a1
    mv   s2, a2
    mv   s3, a3
    bgez s0, ui_dn_pos
    li   s0, 0
ui_dn_pos:
    li   t0, 9999
    ble  s0, t0, ui_dn_ok
    li   s0, 9999
ui_dn_ok:
    mv   a0, s1
    mv   a1, s2
    li   a2, 15
    li   a3, 5
    li   a4, C_BLACK
    jal  core_fill_rect
    mv   a0, s0
    la   a1, ui_numbuf
    jal  ui_num_to_digits
    li   s4, 0
ui_dn_loop:
    la   t0, ui_numbuf
    add  t0, t0, s4
    lbu  a0, 0(t0)
    addi a0, a0, 48
    slli t1, s4, 2
    add  a1, s1, t1
    mv   a2, s2
    mv   a3, s3
    jal  ui_draw_char
    addi s4, s4, 1
    li   t0, 4
    blt  s4, t0, ui_dn_loop
    lw   ra, 28(sp)
    lw   s0, 24(sp)
    lw   s1, 20(sp)
    lw   s2, 16(sp)
    lw   s3, 12(sp)
    lw   s4, 8(sp)
    addi sp, sp, 32
    ret

# ---------------------------------------------------------------
# ui_draw_heart
#   Purpose : 3x3 heart  X.X / XXX / .X.  with top-left at (x, 2)
#   Inputs  : a0 = x, a1 = colour
#   Outputs : none
#   Changes : ABI (a/t registers)
# ---------------------------------------------------------------
ui_draw_heart:
    addi sp, sp, -16
    sw   ra, 12(sp)
    sw   s0, 8(sp)
    sw   s1, 4(sp)
    mv   s0, a0
    mv   s1, a1
    mv   a0, s0
    li   a1, 2
    mv   a2, s1
    jal  core_draw_pixel
    addi a0, s0, 2
    li   a1, 2
    mv   a2, s1
    jal  core_draw_pixel
    mv   a0, s0
    li   a1, 3
    li   a2, 3
    li   a3, 1
    mv   a4, s1
    jal  core_fill_rect
    addi a0, s0, 1
    li   a1, 4
    mv   a2, s1
    jal  core_draw_pixel
    lw   ra, 12(sp)
    lw   s0, 8(sp)
    lw   s1, 4(sp)
    addi sp, sp, 16
    ret

# ---------------------------------------------------------------
# ui_draw_hud
#   Purpose : redraw rows 0..5 (score, hearts, level) and clear hud_dirty
#   Inputs  : globals score, lives, level, cur_theme
#   Outputs : none
#   Changes : ABI (a/t registers)
# ---------------------------------------------------------------
ui_draw_hud:
    addi sp, sp, -16
    sw   ra, 12(sp)
    sw   s0, 8(sp)
    sw   s1, 4(sp)
    li   a0, 0
    li   a1, 0
    li   a2, 32
    li   a3, 6
    li   a4, C_BLACK
    jal  core_fill_rect
    la   t0, score
    lw   a0, 0(t0)
    li   a1, 1
    li   a2, 1
    li   a3, C_HUD_TEXT
    jal  ui_draw_number
    li   s0, 0
ui_hud_heart:
    la   t0, lives
    lw   t0, 0(t0)
    li   a1, C_HEART_OFF
    bge  s0, t0, ui_hud_hcol
    li   a1, C_HEART
ui_hud_hcol:
    slli t1, s0, 2
    addi a0, t1, 17
    jal  ui_draw_heart
    addi s0, s0, 1
    li   t0, 3
    blt  s0, t0, ui_hud_heart
    la   t0, level
    lw   a0, 0(t0)
    addi a0, a0, 48
    li   a1, 29
    li   a2, 1
    la   t0, cur_theme
    lw   t0, 0(t0)
    lw   a3, TH_ACCENT(t0)
    jal  ui_draw_char
    la   t0, hud_dirty
    sw   zero, 0(t0)
    lw   ra, 12(sp)
    lw   s0, 8(sp)
    lw   s1, 4(sp)
    addi sp, sp, 16
    ret

# ---------------------------------------------------------------
# ui_draw_timer_bar
#   Purpose : row 6 bar = time_left_ms / time_limit_ms (32 px)
#   Inputs  : globals time_left_ms, time_limit_ms, frame_count
#   Outputs : none
#   Changes : ABI (a/t registers)
# ---------------------------------------------------------------
ui_draw_timer_bar:
    addi sp, sp, -16
    sw   ra, 12(sp)
    sw   s0, 8(sp)
    sw   s1, 4(sp)
    la   t0, time_left_ms
    lw   t1, 0(t0)              # t1 = time left
    la   t0, time_limit_ms
    lw   t2, 0(t0)              # t2 = limit
    li   s0, 0                  # len
    blez t2, ui_tb_len_done
    bltz t1, ui_tb_len_done
    li   t3, 32
    mul  t3, t1, t3
    divu s0, t3, t2
    li   t3, 32
    ble  s0, t3, ui_tb_len_done
    li   s0, 32
ui_tb_len_done:
    li   s1, C_BAR_OK
    slli t3, t1, 1
    bge  t3, t2, ui_tb_col_done
    li   s1, C_BAR_WARN
    slli t3, t1, 2
    bge  t3, t2, ui_tb_col_done
    li   s1, C_BAR_CRIT
ui_tb_col_done:
    li   t3, WARN_TIME_MS
    bge  t1, t3, ui_tb_draw
    la   t0, frame_count
    lw   t0, 0(t0)
    srli t0, t0, 3
    andi t0, t0, 1
    beqz t0, ui_tb_draw
    li   a0, 0                  # blink: whole row dark
    li   a1, TIMER_ROW
    li   a2, 32
    li   a3, 1
    li   a4, C_BAR_BG
    jal  core_fill_rect
    j    ui_tb_end
ui_tb_draw:
    beqz s0, ui_tb_rest
    li   a0, 0
    li   a1, TIMER_ROW
    mv   a2, s0
    li   a3, 1
    mv   a4, s1
    jal  core_fill_rect
ui_tb_rest:
    li   t0, 32
    bge  s0, t0, ui_tb_end
    mv   a0, s0
    li   a1, TIMER_ROW
    sub  a2, t0, s0
    li   a3, 1
    li   a4, C_BAR_BG
    jal  core_fill_rect
ui_tb_end:
    lw   ra, 12(sp)
    lw   s0, 8(sp)
    lw   s1, 4(sp)
    addi sp, sp, 16
    ret

# ---------------------------------------------------------------
# ui_frame_end   (tail-calls core_sleep)
#   Purpose : frame_count++ and sleep 40 ms
#   Inputs  : none      Outputs : none
#   Changes : ABI (a/t registers)
# ---------------------------------------------------------------
ui_frame_end:
    la   t0, frame_count
    lw   t1, 0(t0)
    addi t1, t1, 1
    sw   t1, 0(t0)
    li   a0, 40
    j    core_sleep

# ---------------------------------------------------------------
# ui_border_pixel   (tail-calls core_draw_pixel)
#   Purpose : plot position p (0..123) on the outer 1-pixel frame
#   Inputs  : a0 = p, a1 = colour
#   Outputs : none
#   Changes : a0, a1, a2, t0
# ---------------------------------------------------------------
ui_border_pixel:
    mv   a2, a1
    li   t0, 31
    blt  a0, t0, ui_bp_top
    li   t0, 62
    blt  a0, t0, ui_bp_right
    li   t0, 93
    blt  a0, t0, ui_bp_bottom
    li   t0, 124                # left side: x = 0, y = 124 - p
    sub  a1, t0, a0
    li   a0, 0
    j    core_draw_pixel
ui_bp_top:
    li   a1, 0
    j    core_draw_pixel
ui_bp_right:
    addi a1, a0, -31
    li   a0, 31
    j    core_draw_pixel
ui_bp_bottom:
    li   t0, 93                 # x = 93 - p, y = 31
    sub  a0, t0, a0
    li   a1, 31
    j    core_draw_pixel

# ---------------------------------------------------------------
# ui_border_runner
#   Purpose : draw the runner head at p and its 6-pixel fading tail
#   Inputs  : a0 = head position 0..123
#   Outputs : none
#   Changes : ABI (a/t registers)
# ---------------------------------------------------------------
ui_border_runner:
    addi sp, sp, -16
    sw   ra, 12(sp)
    sw   s0, 8(sp)
    sw   s1, 4(sp)
    mv   s0, a0
    li   s1, 0
ui_br_loop:
    sub  a0, s0, s1
    bgez a0, ui_br_pos
    addi a0, a0, 124
ui_br_pos:
    slli t0, s1, 2
    la   t1, ui_tail
    add  t1, t1, t0
    lw   a1, 0(t1)
    jal  ui_border_pixel
    addi s1, s1, 1
    li   t0, 7
    blt  s1, t0, ui_br_loop
    lw   ra, 12(sp)
    lw   s0, 8(sp)
    lw   s1, 4(sp)
    addi sp, sp, 16
    ret

.data
ui_menu_lvl: .word 1           # start level chosen in the menu
ui_run_pos:  .word 0           # border runner position (shared by title/menu/help)
ui_s_play:   .asciz "PLAY"
ui_s_help:   .asciz "HELP"
ui_s_sound:  .asciz "SOUND"
ui_s_muted:  .asciz "MUTED"
ui_s_exit:   .asciz "EXIT"
ui_s_bye:    .asciz "BYE!"
    .align 2
ui_menu_txt: .word ui_s_play, ui_s_level, ui_s_help, ui_s_sound, ui_s_exit
.eqv UI_MENU_N 5
.eqv UI_C_DIM  0x7A7A8C        # unselected menu row
.text

# ---------------------------------------------------------------
# ui_title_page
#   Purpose : clear the inner area and draw the static part of a title page
#   Inputs  : a0 = page (0 = logo, 1 = help)
#   Outputs : none
#   Changes : ABI (a/t registers)
# ---------------------------------------------------------------
ui_title_page:
    addi sp, sp, -16
    sw   ra, 12(sp)
    sw   s0, 8(sp)
    mv   s0, a0
    li   a0, 1
    li   a1, 1
    li   a2, 30
    li   a3, 30
    li   a4, C_BLACK
    jal  core_fill_rect
    bnez s0, ui_tp_help
    la   a0, ui_s_runner
    li   a1, 4
    li   a2, 14
    li   a3, C_WHITE
    jal  ui_draw_text
    la   a0, ui_s_lumen
    li   a1, 6
    li   a2, 20
    li   a3, C_GOLD
    jal  ui_draw_text
    j    ui_tp_end
ui_tp_help:
    la   a0, ui_s_wasd
    li   a1, 8
    li   a2, 2
    li   a3, C_PLAYER
    jal  ui_draw_text
    la   a0, ui_s_flare
    li   a1, 2
    li   a2, 8
    li   a3, C_COIN
    jal  ui_draw_text
    la   a0, ui_s_pause
    li   a1, 2
    li   a2, 14
    li   a3, C_KEY
    jal  ui_draw_text
    la   a0, ui_s_mute
    li   a1, 2
    li   a2, 20
    li   a3, C_EXIT_OPEN
    jal  ui_draw_text
    la   a0, ui_s_hi
    li   a1, 4
    li   a2, 26
    li   a3, C_GOLD
    jal  ui_draw_text
    la   t0, high_score
    lw   a0, 0(t0)
    li   a1, 13
    li   a2, 26
    li   a3, C_WHITE
    jal  ui_draw_number
ui_tp_end:
    lw   ra, 12(sp)
    lw   s0, 8(sp)
    addi sp, sp, 16
    ret

# ---------------------------------------------------------------
# ui_runner_step   (private)
#   Purpose : draw the border runner at ui_run_pos and advance it
#   Inputs  : none (ui_run_pos)
#   Outputs : none
#   Changes : ABI (a/t registers)
# ---------------------------------------------------------------
ui_runner_step:
    addi sp, sp, -16
    sw   ra, 12(sp)
    la   t0, ui_run_pos
    lw   a0, 0(t0)
    jal  ui_border_runner
    la   t0, ui_run_pos
    lw   t1, 0(t0)
    addi t1, t1, 1
    li   t2, 124
    blt  t1, t2, ui_rs_store
    li   t1, 0
ui_rs_store:
    sw   t1, 0(t0)
    lw   ra, 12(sp)
    addi sp, sp, 16
    ret

# ---------------------------------------------------------------
# ui_menu_draw   (private)
#   Purpose : draw the 5-item main menu; the selected row is gold with
#             a cyan pointer, the others grey. LEVEL shows the start
#             level digit in that level's theme colour; SOUND shows
#             MUTED when muted.
#   Inputs  : a0 = selected row (0..UI_MENU_N-1)
#   Outputs : none
#   Changes : ABI (s0-s3 saved on stack)
# ---------------------------------------------------------------
ui_menu_draw:
    addi sp, sp, -32
    sw   ra, 28(sp)
    sw   s0, 24(sp)
    sw   s1, 20(sp)
    sw   s2, 16(sp)
    sw   s3, 12(sp)
    mv   s0, a0                 # selected row
    li   a0, 1
    li   a1, 1
    li   a2, 30
    li   a3, 30
    li   a4, C_BLACK
    jal  core_fill_rect
    li   s1, 0                  # row
ui_md_row:
    slli t0, s1, 2              # y = 2 + 6*row
    slli t1, s1, 1
    add  s2, t0, t1
    addi s2, s2, 2
    li   s3, UI_C_DIM           # colour
    bne  s1, s0, ui_md_text
    li   s3, C_GOLD
ui_md_text:
    slli t0, s1, 2
    la   t1, ui_menu_txt
    add  t1, t1, t0
    lw   a0, 0(t1)
    li   t0, 3                  # SOUND row: MUTED when muted
    bne  s1, t0, ui_md_draw
    la   t0, muted
    lw   t0, 0(t0)
    beqz t0, ui_md_draw
    la   a0, ui_s_muted
ui_md_draw:
    li   a1, 4
    mv   a2, s2
    mv   a3, s3
    jal  ui_draw_text
    li   t0, 1                  # LEVEL row: digit in the level's colour
    bne  s1, t0, ui_md_ptr
    la   t0, ui_menu_lvl
    lw   t1, 0(t0)
    addi a0, t1, 48             # '0' + level
    addi t1, t1, -1
    slli t2, t1, 4              # (level-1) * 24 = *16 + *8
    slli t1, t1, 3
    add  t1, t1, t2
    la   t2, theme_tbl
    add  t2, t2, t1
    lw   a3, TH_ACCENT(t2)
    li   a1, 24
    mv   a2, s2
    jal  ui_draw_char
ui_md_ptr:
    bne  s1, s0, ui_md_next     # pointer: (1,y+1) (1,y+2) (1,y+3) (2,y+2)
    li   a0, 1
    addi a1, s2, 1
    li   a2, C_PLAYER
    jal  core_draw_pixel
    li   a0, 1
    addi a1, s2, 2
    li   a2, C_PLAYER
    jal  core_draw_pixel
    li   a0, 1
    addi a1, s2, 3
    li   a2, C_PLAYER
    jal  core_draw_pixel
    li   a0, 2
    addi a1, s2, 2
    li   a2, C_PLAYER
    jal  core_draw_pixel
ui_md_next:
    addi s1, s1, 1
    li   t0, UI_MENU_N
    blt  s1, t0, ui_md_row
    lw   ra, 28(sp)
    lw   s0, 24(sp)
    lw   s1, 20(sp)
    lw   s2, 16(sp)
    lw   s3, 12(sp)
    addi sp, sp, 32
    ret

# ---------------------------------------------------------------
# ui_help_screen   (private)
#   Purpose : controls page (help) until any key, border runner animates
#   Inputs  : none
#   Outputs : none
#   Changes : ABI (a/t registers)
# ---------------------------------------------------------------
ui_help_screen:
    addi sp, sp, -16
    sw   ra, 12(sp)
    li   a0, 1
    jal  ui_title_page
ui_hs_loop:
    jal  ui_runner_step
    jal  core_read_key
    bnez a0, ui_hs_done
    jal  ui_frame_end
    j    ui_hs_loop
ui_hs_done:
    li   a0, SFX_SELECT
    jal  snd_play
    lw   ra, 12(sp)
    addi sp, sp, 16
    ret

# ---------------------------------------------------------------
# ui_title_screen
#   Purpose : animated splash ("MAZE RUNNER LUMEN", blinking SPACE),
#             then the MAIN MENU:  PLAY / LEVEL n / HELP / SOUND / EXIT
#             W,S move   SPACE,ENTER select   A,D change level   M mute
#   Inputs  : none
#   Outputs : a0 = start level 1..NUM_LEVELS (PLAY), or 0 (EXIT)
#   Changes : ABI (s0-s2 saved on stack)
# ---------------------------------------------------------------
ui_title_screen:
    addi sp, sp, -32
    sw   ra, 28(sp)
    sw   s0, 24(sp)
    sw   s1, 20(sp)
    sw   s2, 16(sp)
    li   a0, C_BLACK
    jal  core_clear_screen
    li   a0, JNG_TITLE
    jal  snd_jingle
    jal  core_read_key          # drop keys typed during the jingle
    li   a0, 0
    jal  ui_title_page
    li   s0, 0                  # animation time
    # ================= splash =================
ui_ti_loop:
    li   s2, 0                  # animated rainbow "MAZE"
ui_ti_maze:
    srli t0, s0, 3
    add  t0, t0, s2
    andi t0, t0, 3
    slli t0, t0, 2
    la   t1, ui_rainbow
    add  t1, t1, t0
    lw   a3, 0(t1)
    la   t2, ui_s_maze
    add  t2, t2, s2
    lbu  a0, 0(t2)
    slli t3, s2, 3              # x = 2 + 7*i
    sub  a1, t3, s2
    addi a1, a1, 2
    li   a2, 2
    jal  ui_draw_char2x
    addi s2, s2, 1
    li   t0, 4
    blt  s2, t0, ui_ti_maze
    srli t0, s0, 3              # blinking "SPACE"
    andi t0, t0, 1
    beqz t0, ui_ti_spoff
    la   a0, ui_s_space
    li   a1, 6
    li   a2, 26
    li   a3, C_WHITE
    jal  ui_draw_text
    j    ui_ti_border
ui_ti_spoff:
    li   a0, 6
    li   a1, 26
    li   a2, 19
    li   a3, 5
    li   a4, C_BLACK
    jal  core_fill_rect
ui_ti_border:
    jal  ui_runner_step
    jal  core_read_key
    beqz a0, ui_ti_next
    li   t0, KEY_SPACE
    beq  a0, t0, ui_ti_menu
    li   t0, KEY_ENTER
    beq  a0, t0, ui_ti_menu
    li   t0, 13
    beq  a0, t0, ui_ti_menu
    li   t0, KEY_M
    bne  a0, t0, ui_ti_next
    jal  snd_toggle_mute
ui_ti_next:
    addi s0, s0, 1
    jal  ui_frame_end
    j    ui_ti_loop
    # ================= main menu =================
ui_ti_menu:
    li   a0, SFX_SELECT
    jal  snd_play
    li   s1, 0                  # selected row
ui_mn_redraw:
    mv   a0, s1
    jal  ui_menu_draw
ui_mn_loop:
    jal  ui_runner_step
    jal  core_read_key
    beqz a0, ui_mn_next
    li   t0, KEY_W
    beq  a0, t0, ui_mn_up
    li   t0, KEY_S
    beq  a0, t0, ui_mn_down
    li   t0, KEY_A
    beq  a0, t0, ui_mn_left
    li   t0, KEY_D
    beq  a0, t0, ui_mn_right
    li   t0, KEY_M
    beq  a0, t0, ui_mn_mute
    li   t0, KEY_SPACE
    beq  a0, t0, ui_mn_select
    li   t0, KEY_ENTER
    beq  a0, t0, ui_mn_select
    li   t0, 13
    beq  a0, t0, ui_mn_select
ui_mn_next:
    jal  ui_frame_end
    j    ui_mn_loop
ui_mn_up:
    addi s1, s1, -1
    bgez s1, ui_mn_moved
    li   s1, UI_MENU_N
    addi s1, s1, -1
    j    ui_mn_moved
ui_mn_down:
    addi s1, s1, 1
    li   t0, UI_MENU_N
    blt  s1, t0, ui_mn_moved
    li   s1, 0
ui_mn_moved:
    li   a0, SFX_STEP
    jal  snd_play
    j    ui_mn_redraw
ui_mn_left:
    li   t0, 1
    bne  s1, t0, ui_mn_next
    la   t0, ui_menu_lvl
    lw   t1, 0(t0)
    addi t1, t1, -1
    bgtz t1, ui_mn_lvl_store
    li   t1, NUM_LEVELS
    j    ui_mn_lvl_store
ui_mn_right:
    li   t0, 1
    bne  s1, t0, ui_mn_next
ui_mn_lvl_inc:
    la   t0, ui_menu_lvl
    lw   t1, 0(t0)
    addi t1, t1, 1
    li   t2, NUM_LEVELS
    ble  t1, t2, ui_mn_lvl_store
    li   t1, 1
ui_mn_lvl_store:
    sw   t1, 0(t0)
    li   a0, SFX_SELECT
    jal  snd_play
    j    ui_mn_redraw
ui_mn_mute:
    jal  snd_toggle_mute
    j    ui_mn_redraw
ui_mn_select:
    beqz s1, ui_mn_play
    li   t0, 1
    beq  s1, t0, ui_mn_lvl_inc
    li   t0, 2
    beq  s1, t0, ui_mn_help
    li   t0, 3
    beq  s1, t0, ui_mn_mute
    # ---- EXIT: goodbye card ----
    li   a0, C_BLACK
    jal  core_clear_screen
    la   a0, ui_s_bye
    li   a1, 2
    li   a2, 11
    li   a3, C_GOLD
    jal  ui_draw_text2x
    li   a0, 800
    jal  core_sleep
    li   a0, 0
    j    ui_ti_ret
ui_mn_help:
    li   a0, SFX_SELECT
    jal  snd_play
    jal  ui_help_screen
    j    ui_mn_redraw
ui_mn_play:
    li   a0, SFX_SELECT
    jal  snd_play
    la   t0, ui_menu_lvl
    lw   a0, 0(t0)
ui_ti_ret:
    lw   ra, 28(sp)
    lw   s0, 24(sp)
    lw   s1, 20(sp)
    lw   s2, 16(sp)
    addi sp, sp, 32
    ret

# ---------------------------------------------------------------
# ui_level_intro
#   Purpose : "LEVEL n" card with theme name, ~2 s, blocking
#   Inputs  : globals level, fog_radius, level_names, cur_theme
#   Outputs : none
#   Changes : ABI (a/t registers)
# ---------------------------------------------------------------
ui_level_intro:
    addi sp, sp, -32
    sw   ra, 28(sp)
    sw   s0, 24(sp)
    sw   s1, 20(sp)
    sw   s2, 16(sp)
    li   a0, C_BLACK
    jal  core_clear_screen
    la   t0, cur_theme
    lw   t0, 0(t0)
    lw   s2, TH_ACCENT(t0)      # accent colour
    la   a0, ui_s_level
    li   a1, 6
    li   a2, 6
    li   a3, C_WHITE
    jal  ui_draw_text
    la   t0, level
    lw   s0, 0(t0)
    addi a0, s0, 48
    li   a1, 13
    li   a2, 13
    mv   a3, s2
    jal  ui_draw_char2x
    la   t0, level_names        # theme name, centred at y = 26
    addi t1, s0, -1
    slli t1, t1, 2
    add  t0, t0, t1
    lw   s1, 0(t0)
    li   t2, 0                  # strlen
ui_li_len:
    add  t3, s1, t2
    lbu  t3, 0(t3)
    beqz t3, ui_li_lend
    addi t2, t2, 1
    j    ui_li_len
ui_li_lend:
    slli t2, t2, 2
    li   t3, 33
    sub  t3, t3, t2             # 32 - 4*len + 1
    srli a1, t3, 1
    mv   a0, s1
    li   a2, 26
    mv   a3, s2
    jal  ui_draw_text
    la   t0, fog_radius
    lw   t0, 0(t0)
    blez t0, ui_li_nofog
    la   a0, ui_s_fog
    li   a1, 10
    li   a2, 1
    li   a3, 0x808080
    jal  ui_draw_text
ui_li_nofog:
    li   a0, JNG_LEVEL
    jal  snd_jingle
    li   a0, 900
    jal  core_sleep
    lw   ra, 28(sp)
    lw   s0, 24(sp)
    lw   s1, 20(sp)
    lw   s2, 16(sp)
    addi sp, sp, 32
    ret

# ---------------------------------------------------------------
# ui_level_clear
#   Purpose : score tally animation, then wait for SPACE / ENTER
#   Inputs  : a0 = time bonus, a1 = life bonus  (score already includes them)
#   Outputs : none
#   Changes : ABI (a/t registers)
# ---------------------------------------------------------------
ui_level_clear:
    addi sp, sp, -32
    sw   ra, 28(sp)
    sw   s0, 24(sp)
    sw   s1, 20(sp)
    sw   s2, 16(sp)
    sw   s3, 12(sp)
    sw   s4, 8(sp)
    mv   s0, a0
    mv   s1, a1
    li   a0, C_BLACK
    jal  core_clear_screen
    la   t0, cur_theme
    lw   t0, 0(t0)
    lw   a3, TH_ACCENT(t0)
    la   a0, ui_s_clear
    li   a1, 4
    li   a2, 2
    jal  ui_draw_text
    la   a0, ui_s_time
    li   a1, 1
    li   a2, 9
    li   a3, C_WHITE
    jal  ui_draw_text
    mv   a0, s0
    li   a1, 17
    li   a2, 9
    li   a3, C_WHITE
    jal  ui_draw_number
    la   a0, ui_s_life
    li   a1, 1
    li   a2, 15
    li   a3, C_WHITE
    jal  ui_draw_text
    mv   a0, s1
    li   a1, 17
    li   a2, 15
    li   a3, C_WHITE
    jal  ui_draw_number
    la   a0, ui_s_pts
    li   a1, 1
    li   a2, 21
    li   a3, C_WHITE
    jal  ui_draw_text
    li   a0, JNG_CLEAR
    jal  snd_jingle
    la   t0, score
    lw   s3, 0(t0)              # end value
    sub  s2, s3, s0
    sub  s2, s2, s1             # start value
    bgez s2, ui_lc_start
    li   s2, 0
ui_lc_start:
    li   s4, 0                  # step counter
ui_lc_count:
    bge  s2, s3, ui_lc_final
    mv   a0, s2
    li   a1, 17
    li   a2, 21
    li   a3, C_GOLD
    jal  ui_draw_number
    li   t0, 5
    remu t0, s4, t0
    bnez t0, ui_lc_nosnd
    li   a0, SFX_TICK
    jal  snd_play
ui_lc_nosnd:
    li   a0, 15
    jal  core_sleep
    addi s2, s2, 10
    addi s4, s4, 1
    j    ui_lc_count
ui_lc_final:
    mv   a0, s3
    li   a1, 17
    li   a2, 21
    li   a3, C_GOLD
    jal  ui_draw_number
    jal  core_read_key          # drop stale key
    li   s4, 0
ui_lc_wait:
    srli t0, s4, 3
    andi t0, t0, 1
    beqz t0, ui_lc_off
    la   a0, ui_s_space
    li   a1, 6
    li   a2, 27
    li   a3, C_WHITE
    jal  ui_draw_text
    j    ui_lc_key
ui_lc_off:
    li   a0, 6
    li   a1, 27
    li   a2, 19
    li   a3, 5
    li   a4, C_BLACK
    jal  core_fill_rect
ui_lc_key:
    jal  core_read_key
    li   t0, KEY_SPACE
    beq  a0, t0, ui_lc_done
    li   t0, KEY_ENTER
    beq  a0, t0, ui_lc_done
    li   t0, 13
    beq  a0, t0, ui_lc_done
    addi s4, s4, 1
    jal  ui_frame_end
    j    ui_lc_wait
ui_lc_done:
    lw   ra, 28(sp)
    lw   s0, 24(sp)
    lw   s1, 20(sp)
    lw   s2, 16(sp)
    lw   s3, 12(sp)
    lw   s4, 8(sp)
    addi sp, sp, 32
    ret

# ---------------------------------------------------------------
# ui_game_over
#   Purpose : GAME OVER screen; row 26 cycles score / NEW HI! / R:RETRY
#   Inputs  : globals score, new_high
#   Outputs : a0 = 1 retry (R / SPACE / ENTER), 0 back to title (Q)
#   Changes : ABI (a/t registers)
# ---------------------------------------------------------------
ui_game_over:
    addi sp, sp, -32
    sw   ra, 28(sp)
    sw   s0, 24(sp)
    sw   s1, 20(sp)
    sw   s2, 16(sp)
    sw   s3, 12(sp)
    sw   s4, 8(sp)
    li   a0, C_BLACK
    jal  core_clear_screen
    la   a0, ui_s_game
    li   a1, 2
    li   a2, 2
    li   a3, C_ENEMY
    jal  ui_draw_text2x
    la   a0, ui_s_over
    li   a1, 2
    li   a2, 13
    li   a3, C_ENEMY
    jal  ui_draw_text2x
    li   a0, JNG_GAMEOVER
    jal  snd_jingle
    jal  core_read_key          # drop keys typed during the jingle
    la   t0, new_high
    lw   t0, 0(t0)
    addi s2, t0, 2              # number of row-26 phases
    li   s0, 0                  # time
    li   s1, -1                 # last phase drawn
ui_go_loop:
    li   t0, 40
    divu t1, s0, t0
    remu s4, t1, s2
    beq  s4, s1, ui_go_key
    mv   s1, s4
    li   a0, 1
    li   a1, 26
    li   a2, 30
    li   a3, 5
    li   a4, C_BLACK
    jal  core_fill_rect
    beqz s4, ui_go_score
    addi t0, s2, -1
    beq  s4, t0, ui_go_retry
    la   a0, ui_s_newhi
    li   a1, 2
    li   a2, 26
    li   a3, C_GOLD
    jal  ui_draw_text
    j    ui_go_key
ui_go_score:
    la   t0, score
    lw   a0, 0(t0)
    li   a1, 9
    li   a2, 26
    li   a3, C_WHITE
    jal  ui_draw_number
    j    ui_go_key
ui_go_retry:
    la   a0, ui_s_retry
    li   a1, 2
    li   a2, 26
    li   a3, C_WHITE
    jal  ui_draw_text
ui_go_key:
    jal  core_read_key
    beqz a0, ui_go_next
    li   t0, KEY_R
    beq  a0, t0, ui_go_yes
    li   t0, KEY_SPACE
    beq  a0, t0, ui_go_yes
    li   t0, KEY_ENTER
    beq  a0, t0, ui_go_yes
    li   t0, KEY_Q
    beq  a0, t0, ui_go_no
    li   t0, KEY_M
    bne  a0, t0, ui_go_next
    jal  snd_toggle_mute
ui_go_next:
    addi s0, s0, 1
    jal  ui_frame_end
    j    ui_go_loop
ui_go_yes:
    li   a0, 1
    j    ui_go_ret
ui_go_no:
    li   a0, 0
ui_go_ret:
    lw   ra, 28(sp)
    lw   s0, 24(sp)
    lw   s1, 20(sp)
    lw   s2, 16(sp)
    lw   s3, 12(sp)
    lw   s4, 8(sp)
    addi sp, sp, 32
    ret

# ---------------------------------------------------------------
# ui_fw_ring
#   Purpose : plot the 8 points of a firework ring (axes + diagonals)
#   Inputs  : a0 = cx, a1 = cy, a2 = radius, a3 = colour
#   Outputs : none
#   Changes : ABI (a/t registers)
# ---------------------------------------------------------------
ui_fw_ring:
    addi sp, sp, -32
    sw   ra, 28(sp)
    sw   s0, 24(sp)
    sw   s1, 20(sp)
    sw   s2, 16(sp)
    sw   s3, 12(sp)
    sw   s4, 8(sp)
    mv   s0, a0
    mv   s1, a1
    mv   s2, a2
    mv   s3, a3
    li   s4, 0
ui_fr_loop:
    la   t0, ui_ring_sgn
    slli t1, s4, 1
    add  t0, t0, t1
    lb   t2, 0(t0)
    lb   t3, 1(t0)
    mul  t2, t2, s2
    mul  t3, t3, s2
    add  a0, s0, t2
    add  a1, s1, t3
    mv   a2, s3
    jal  core_draw_pixel
    addi s4, s4, 1
    li   t0, 8
    blt  s4, t0, ui_fr_loop
    lw   ra, 28(sp)
    lw   s0, 24(sp)
    lw   s1, 20(sp)
    lw   s2, 16(sp)
    lw   s3, 12(sp)
    lw   s4, 8(sp)
    addi sp, sp, 32
    ret

# ---------------------------------------------------------------
# ui_fw_step
#   Purpose : advance firework burst b by one radius step
#            (rad < 0 = waiting; rad = currently drawn ring 0..4)
#   Inputs  : a0 = burst index 0..2
#   Outputs : none
#   Changes : ABI (a/t registers)
# ---------------------------------------------------------------
ui_fw_step:
    addi sp, sp, -16
    sw   ra, 12(sp)
    sw   s0, 8(sp)              # byte offset of burst
    sw   s1, 4(sp)              # radius
    slli s0, a0, 2
    la   t0, ui_fw_r
    add  t0, t0, s0
    lw   s1, 0(t0)
    bgez s1, ui_fs_grow
    addi s1, s1, 1
    bltz s1, ui_fs_store
    li   a0, 24                 # wake up: pick centre + colour
    jal  core_rand
    addi a0, a0, 4
    la   t0, ui_fw_x
    add  t0, t0, s0
    sw   a0, 0(t0)
    li   a0, 24
    jal  core_rand
    addi a0, a0, 4
    la   t0, ui_fw_y
    add  t0, t0, s0
    sw   a0, 0(t0)
    li   a0, 4
    jal  core_rand
    slli a0, a0, 2
    la   t0, ui_rainbow
    add  t0, t0, a0
    lw   t1, 0(t0)
    la   t0, ui_fw_c
    add  t0, t0, s0
    sw   t1, 0(t0)
    j    ui_fs_draw
ui_fs_grow:
    la   t0, ui_fw_x            # erase the old ring
    add  t0, t0, s0
    lw   a0, 0(t0)
    la   t0, ui_fw_y
    add  t0, t0, s0
    lw   a1, 0(t0)
    mv   a2, s1
    li   a3, C_BLACK
    jal  ui_fw_ring
    addi s1, s1, 1
    li   t0, 4
    ble  s1, t0, ui_fs_draw
    li   s1, -3                 # finished: rest a few steps
ui_fs_store:
    la   t0, ui_fw_r
    add  t0, t0, s0
    sw   s1, 0(t0)
    j    ui_fs_end
ui_fs_draw:
    la   t0, ui_fw_r
    add  t0, t0, s0
    sw   s1, 0(t0)
    la   t0, ui_fw_x
    add  t0, t0, s0
    lw   a0, 0(t0)
    la   t0, ui_fw_y
    add  t0, t0, s0
    lw   a1, 0(t0)
    mv   a2, s1
    la   t0, ui_fw_c
    add  t0, t0, s0
    lw   a3, 0(t0)
    jal  ui_fw_ring
ui_fs_end:
    lw   ra, 12(sp)
    lw   s0, 8(sp)
    lw   s1, 4(sp)
    addi sp, sp, 16
    ret

# ---------------------------------------------------------------
# ui_victory
#   Purpose : YOU WIN! with fireworks, blocks until any key
#   Inputs  : global score
#   Outputs : none
#   Changes : ABI (a/t registers)
# ---------------------------------------------------------------
ui_victory:
    addi sp, sp, -32
    sw   ra, 28(sp)
    sw   s0, 24(sp)
    sw   s1, 20(sp)
    li   a0, C_BLACK
    jal  core_clear_screen
    la   t0, ui_fw_r            # staggered start
    li   t1, -1
    sw   t1, 0(t0)
    li   t1, -6
    sw   t1, 4(t0)
    li   t1, -11
    sw   t1, 8(t0)
    li   a0, JNG_VICTORY
    jal  snd_jingle
    jal  core_read_key          # drop keys typed during the jingle
    li   s0, 0
ui_vi_loop:
    andi t0, s0, 1
    bnez t0, ui_vi_text         # fireworks step every 2nd frame
    li   s1, 0
ui_vi_burst:
    mv   a0, s1
    jal  ui_fw_step
    addi s1, s1, 1
    li   t0, 3
    blt  s1, t0, ui_vi_burst
ui_vi_text:
    la   a0, ui_s_you
    li   a1, 6
    li   a2, 2
    li   a3, C_GOLD
    jal  ui_draw_text2x
    la   a0, ui_s_win
    li   a1, 2
    li   a2, 13
    li   a3, C_GOLD
    jal  ui_draw_text2x
    la   t0, score
    lw   a0, 0(t0)
    li   a1, 9
    li   a2, 26
    li   a3, C_WHITE
    jal  ui_draw_number
    jal  core_read_key
    bnez a0, ui_vi_done
    addi s0, s0, 1
    jal  ui_frame_end
    j    ui_vi_loop
ui_vi_done:
    lw   ra, 28(sp)
    lw   s0, 24(sp)
    lw   s1, 20(sp)
    addi sp, sp, 32
    ret

# ---------------------------------------------------------------
# ui_pause_overlay
#   Purpose : PAUSE panel with accent border over the maze
#   Inputs  : global cur_theme
#   Outputs : none
#   Changes : ABI (a/t registers)
# ---------------------------------------------------------------
ui_pause_overlay:
    addi sp, sp, -16
    sw   ra, 12(sp)
    sw   s0, 8(sp)
    li   a0, 4
    li   a1, 14
    li   a2, 24
    li   a3, 9
    li   a4, C_PANEL
    jal  core_fill_rect
    la   t0, cur_theme
    lw   t0, 0(t0)
    lw   s0, TH_ACCENT(t0)
    li   a0, 4
    li   a1, 14
    li   a2, 24
    li   a3, 1
    mv   a4, s0
    jal  core_fill_rect
    li   a0, 4
    li   a1, 22
    li   a2, 24
    li   a3, 1
    mv   a4, s0
    jal  core_fill_rect
    li   a0, 4
    li   a1, 14
    li   a2, 1
    li   a3, 9
    mv   a4, s0
    jal  core_fill_rect
    li   a0, 27
    li   a1, 14
    li   a2, 1
    li   a3, 9
    mv   a4, s0
    jal  core_fill_rect
    la   a0, ui_s_pausep
    li   a1, 6
    li   a2, 17
    li   a3, C_WHITE
    jal  ui_draw_text
    lw   ra, 12(sp)
    lw   s0, 8(sp)
    addi sp, sp, 16
    ret

# >>>>>>>>>>>>>>>> src\audio.asm >>>>>>>>>>>>>>>>
# =====================================================================
#  audio.asm  --  Phase 5B : sound effects, jingles, background music
#  Prefix: snd_      (RARS MIDI: ecall 31 async, ecall 33 blocking)
# =====================================================================
.data
snd_step:       .word 0
snd_timer:      .word 0

# SFX table: 4 words per id (pitch, ms, instrument, volume), index = id
snd_sfx_tbl:
    .word 0,   0,   0,   0        # 0 unused
    .word 96,  20,  115, 25       # 1 STEP
    .word 40,  80,  117, 70       # 2 BUMP
    .word 84,  90,  80,  90       # 3 COIN (first note)
    .word 72,  45,  9,   110      # 4 KEY (arpeggio handled in code)
    .word 46,  150, 30,  90       # 5 LOCKED
    .word 88,  300, 14,  90       # 6 CLOCK
    .word 36,  400, 118, 127      # 7 HIT
    .word 100, 500, 98,  100      # 8 FLARE
    .word 100, 30,  115, 90       # 9 TICK
    .word 79,  60,  80,  90       # 10 SELECT
snd_coin2:      .word 91, 140, 80, 80
snd_key_notes:  .byte 72, 76, 79, 84

# Jingles: (pitch, ms) halfword pairs, ms = 0 ends the list
    .align 2
snd_jng_title:
    .half 57,150, 60,150, 64,150, 69,150, 72,150, 76,150, 81,150, 84,300, 0,0
snd_jng_level:
    .half 67,150, 71,150, 74,150, 79,300, 0,0
snd_jng_clear:
    .half 72,100, 76,100, 79,100, 84,150, 0,50, 88,100, 91,100, 96,200, 0,0
snd_jng_over:
    .half 67,350, 63,350, 60,350, 55,700, 0,0
snd_jng_win:
    .half 72,120, 72,120, 72,120, 76,200, 72,120, 76,160, 79,400, 0,60, 79,120, 84,500, 0,0
    .align 2
snd_jng_ptrs:   .word 0, snd_jng_title, snd_jng_level, snd_jng_clear, snd_jng_over, snd_jng_win
snd_jng_inst:   .word 0, 81, 11, 9, 19, 61

# Bass patterns, 16 steps per level (0 = rest)
snd_bass:
    # GLADE: calm C minor
    .byte 36,0,0,0, 43,0,0,0, 39,0,0,0, 41,0,43,0
    # FROST: sparse A minor
    .byte 33,0,0,0, 0,0,0,0, 40,0,0,0, 0,0,38,0
    # INFERNO: driving E phrygian
    .byte 40,40,0,40, 41,0,40,40, 43,40,0,40, 41,40,38,40

.text
# ---------------------------------------------------------------
# snd_play
#   Purpose : play a sound effect (non-blocking, KEY is a short arpeggio)
#   Inputs  : a0 = SFX_* id
#   Outputs : none
#   Changes : ABI (a0-a3, a7, t0-t3)
# ---------------------------------------------------------------
snd_play:
    la   t0, muted
    lw   t0, 0(t0)
    bnez t0, snd_play_ret
    li   t0, 1
    blt  a0, t0, snd_play_ret         # id < 1
    li   t0, 10
    bgt  a0, t0, snd_play_ret         # id > 10
    li   t0, SFX_KEY
    beq  a0, t0, snd_play_key
    slli t1, a0, 4                    # id * 16 bytes
    la   t2, snd_sfx_tbl
    add  t2, t2, t1
    lw   a0, 0(t2)
    lw   a1, 4(t2)
    lw   a2, 8(t2)
    lw   a3, 12(t2)
    li   a7, 31
    ecall
    li   t0, SFX_COIN
    srli t1, t1, 4
    bne  t1, t0, snd_play_ret
    # coin: second, higher note
    la   t2, snd_coin2
    lw   a0, 0(t2)
    lw   a1, 4(t2)
    lw   a2, 8(t2)
    lw   a3, 12(t2)
    li   a7, 31
    ecall
snd_play_ret:
    ret
snd_play_key:
    la   t4, snd_key_notes
    li   t5, 0
snd_play_key_loop:
    add  t6, t4, t5
    lbu  a0, 0(t6)
    li   a1, 45
    li   a2, 9
    li   a3, 110
    li   a7, 33
    ecall
    addi t5, t5, 1                    # ecall does not touch t4-t6
    li   t6, 4
    blt  t5, t6, snd_play_key_loop
    ret

# ---------------------------------------------------------------
# snd_jingle
#   Purpose : play a jingle (blocking, ecall 33, rests use core_sleep)
#   Inputs  : a0 = JNG_* id
#   Outputs : none
#   Changes : ABI
# ---------------------------------------------------------------
snd_jingle:
    la   t0, muted
    lw   t0, 0(t0)
    bnez t0, snd_jingle_exit
    li   t0, 1
    blt  a0, t0, snd_jingle_exit
    li   t0, 5
    bgt  a0, t0, snd_jingle_exit
    addi sp, sp, -16
    sw   ra, 12(sp)
    sw   s0, 8(sp)
    sw   s1, 4(sp)
    slli t1, a0, 2
    la   t2, snd_jng_ptrs
    add  t2, t2, t1
    lw   s0, 0(t2)                    # s0 = note pointer
    la   t2, snd_jng_inst
    add  t2, t2, t1
    lw   s1, 0(t2)                    # s1 = instrument
snd_jingle_loop:
    lhu  a0, 0(s0)                    # pitch
    lhu  a1, 2(s0)                    # ms
    beqz a1, snd_jingle_done
    beqz a0, snd_jingle_rest
    mv   a2, s1
    li   a3, 100
    li   a7, 33
    ecall
    j    snd_jingle_next
snd_jingle_rest:
    mv   a0, a1
    li   a7, 32
    ecall
snd_jingle_next:
    addi s0, s0, 4
    j    snd_jingle_loop
snd_jingle_done:
    lw   ra, 12(sp)
    lw   s0, 8(sp)
    lw   s1, 4(sp)
    addi sp, sp, 16
snd_jingle_exit:
    ret

# ---------------------------------------------------------------
# snd_music_tick
#   Purpose : once per frame; plays the level bassline, tempo doubles
#             when time_left < 25% of the limit
#   Inputs  : none (reads level, time_left_ms, time_limit_ms)
#   Outputs : none
#   Changes : ABI
# ---------------------------------------------------------------
snd_music_tick:
    la   t0, muted
    lw   t0, 0(t0)
    bnez t0, snd_music_ret
    la   t0, level
    lw   t0, 0(t0)
    li   t1, 1
    bge  t0, t1, snd_music_lo_ok
    li   t0, 1
snd_music_lo_ok:
    li   t1, NUM_LEVELS
    ble  t0, t1, snd_music_hi_ok
    li   t0, NUM_LEVELS
snd_music_hi_ok:
    li   t1, 9
    sub  t1, t1, t0                   # step length: 8, 7, 6 frames
    la   t2, time_left_ms
    lw   t2, 0(t2)
    slli t2, t2, 2
    la   t3, time_limit_ms
    lw   t3, 0(t3)
    bge  t2, t3, snd_music_len_ok
    srli t1, t1, 1                    # panic tempo
snd_music_len_ok:
    la   t4, snd_timer
    lw   t5, 0(t4)
    addi t5, t5, 1
    sw   t5, 0(t4)
    blt  t5, t1, snd_music_ret
    sw   zero, 0(t4)                  # new step
    la   t4, snd_step
    lw   t5, 0(t4)
    addi t6, t5, 1
    sw   t6, 0(t4)
    andi t5, t5, 15
    addi t0, t0, -1
    slli t0, t0, 4                    # level pattern offset
    add  t0, t0, t5
    la   t2, snd_bass
    add  t2, t2, t0
    lbu  a0, 0(t2)
    beqz a0, snd_music_ret            # rest
    li   t2, 30
    mul  a1, t1, t2                   # ms = step frames * 30
    li   a2, 38
    li   a3, 60
    li   a7, 31
    ecall
snd_music_ret:
    ret

# ---------------------------------------------------------------
# snd_toggle_mute
#   Purpose : flip muted; plays SFX_SELECT when un-muting
#   Inputs  : none
#   Outputs : none
#   Changes : ABI
# ---------------------------------------------------------------
snd_toggle_mute:
    addi sp, sp, -16
    sw   ra, 12(sp)
    la   t0, muted
    lw   t1, 0(t0)
    xori t1, t1, 1
    sw   t1, 0(t0)
    bnez t1, snd_toggle_done
    li   a0, SFX_SELECT
    jal  ra, snd_play
snd_toggle_done:
    lw   ra, 12(sp)
    addi sp, sp, 16
    ret

