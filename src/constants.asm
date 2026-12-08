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
