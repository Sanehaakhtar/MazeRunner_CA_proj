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
