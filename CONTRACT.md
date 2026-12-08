# CONTRACT: the rules every agent follows

This file is the single source of truth. Every phase brief says "read CONTRACT.md". If something here conflicts with a phase file, **this file wins**.

Game: **MAZE RUNNER: LUMEN**, written in RISC-V assembly for RARS 1.6. Bitmap display is 32×32 units at `0x10040000`. Input is Keyboard MMIO.

---

## 1. Agent rules (these save tokens)

1. **Read only** `CONTRACT.md`, your own `phases/PHASE-N-*.md`, `src/constants.asm` and `src/globals.asm`. Do **not** read other modules' source; their APIs are in §6.
2. **Write only the files your phase owns** (§3). Never edit `constants.asm` or `globals.asm` in phases 2–5. If you need private data, put a `.data` block at the top of your own file, with every label prefixed by your module prefix.
3. Write each file in one go. Don't re-read a file you just wrote. To fix an error, edit only the line RARS reports.
4. Verify with `build.ps1` (§8). A phase is not done until its **Definition of Done** passes.
5. Don't paste code into chat. End with a final message of **at most 10 lines**: files written, tests run and their result, any deviation from the contract.
6. Prefer simple, readable code over clever code. Correct beats clever.

---

## 2. Project layout

```
build.ps1            concatenates everything into build/maze_runner.asm (+ RARS check/run)
src/constants.asm    .eqv constants          (CONTRACT, read-only)
src/globals.asm      shared .data state      (CONTRACT, read-only)
src/main.asm         entry: main -> game_main -> exit   (Phase 1)
src/core.asm         pixels, keys, RNG, time, sleep      (Phase 1)
src/maze.asm         maze generator + queries            (Phase 2)
src/render.asm       maze/fog/actor drawing + FX         (Phase 3)
src/actors.asm       player + enemies                    (Phase 4)
src/game.asm         game loop, levels, timer, states    (Phase 4)
src/ui.asm           font, HUD, all screens              (Phase 5A)
src/audio.asm        sfx, jingles, music                 (Phase 5B)
stubs/<m>.asm        stub version of each module (all labels, return 0)  (Phase 1)
tests/test_<m>.asm   test entry programs (own `main`, end with ecall 10)
tools/rars1_6.jar    RARS (user downloads)
analysis/, ripes/, report/   Phase 7
```

The build output is **one file**, `build/maze_runner.asm`. That file is what you open in RARS and what you submit.

---

## 3. File ownership (parallel safety)

| Phase | Owns (may write) | Prefix |
|---|---|---|
| 1 | `src/main.asm`, `src/core.asm`, `stubs/*.asm`, `tests/test_core.asm`, `README.md` | `core_` |
| 2 | `src/maze.asm`, `tests/test_maze.asm` | `maze_` |
| 3 | `src/render.asm`, `tests/test_render.asm` | `ren_` |
| 4 | `src/actors.asm`, `src/game.asm`, `tests/test_actors.asm` | `act_`, `game_` |
| 5A | `src/ui.asm`, `tests/test_ui.asm` | `ui_` |
| 5B | `src/audio.asm`, `tests/test_audio.asm` | `snd_` |
| 6 | anything (integrator) | — |
| 7 | `analysis/`, `ripes/`, `report/`, plus optimisations in `src/` | — |

**Every label** in a module, including loop labels, starts with that module's prefix. Examples: `maze_gen_loop`, `ren_win_next`. RARS has no local labels, so this prefix is the only thing that prevents duplicate-label errors.

---

## 4. Assembly conventions

- **Standard RISC-V ABI.** Arguments go in `a0`–`a7` and results come back in `a0`/`a1`. `t0`–`t6` and `a0`–`a7` are caller-saved, so assume they are destroyed after any `jal`. `s0`–`s11` and `ra` must be preserved: push them on the stack if you use them.
- Stack frames use `addi sp, sp, -16` (or a multiple of 16), save `ra` and any `sN`, and restore before `ret`.
- **Most common bug:** keeping a loop counter in a `t` register across a `jal`. Anything that must survive a call (loop counters, x/y, pointers) goes in `s` registers that you saved on the stack.
- **Global state lives in memory** (`globals.asm`), never in registers across calls. To read: `la t0, score` then `lw t1, 0(t0)`.
- Arrays `maze` and `seen` are **bytes**: `index = (y << 5) + x`. Use `lbu`/`sb`.
- Screen pixel for maze cell (x, y) is (x, y + MAZE_TOP).
- **Never** use `ecall 9` (sbrk), because the heap is the display.
- Conditional branches reach only ±4 KB. If RARS says "out of range", invert the branch and use `j`.
- No `.include`, no `.globl` except `main`. `.eqv` names come only from `constants.asm`; you may add private `.eqv` names with your prefix at the top of your own file.
- Each module file starts with an optional `.data` block (private data) and then `.text`.

**Mandatory header on every procedure** (a PDF requirement):
```asm
# ---------------------------------------------------------------
# maze_is_wall
#   Purpose : tells if (x,y) blocks movement
#   Inputs  : a0 = x, a1 = y   (maze coords)
#   Outputs : a0 = 1 wall / out of bounds, 0 walkable
#   Changes : a0, t0, t1
# ---------------------------------------------------------------
```

**RV32I-only routines.** Part 3 of the project runs these in RIPES, so they must use no `mul`, `div`, `rem` or `ecall`, must not call other procedures, and must touch only their inputs and named globals:
`core_lfsr_next`, `maze_is_wall`, `act_enemy_at`, `ui_num_to_digits`.

---

## 5. Screen & visual design

```
row 0        black
rows 1..5    HUD: score 4 digits at x=1,5,9,13 (white) | hearts at x=17,21,25 (rows 2-4) | level digit at x=29 (theme accent)
row 6        timer bar, 32 px wide, drains right->left (green >=50%, yellow >=25%, red below; blinks in last 10 s)
rows 7..31   maze 32x25 (col 31 = wall)
```
Font: 3×5 pixel glyphs with a 4 px advance (8 characters per line). The 2× font is 6×10 with a 7 px advance. Heart glyph (3×3): `X.X / XXX / .X.`

Themes are in `theme_tbl`, one per level: **GLADE** (green), **FROST** (blue), **INFERNO** (red). Fixed colours are the `C_*` names in `constants.asm`.

---

## 6. Module APIs

All procedures follow §4. Changes = "ABI" means it may clobber any `a`/`t` register.

### core (Phase 1)
| Procedure | In | Out | Notes |
|---|---|---|---|
| `core_draw_pixel` | a0=x, a1=y, a2=colour | — | screen coords 0..31, no bounds check. Changes t0,t1 only |
| `core_fill_rect` | a0=x, a1=y, a2=w, a3=h, a4=colour | — | screen coords |
| `core_clear_screen` | a0=colour | — | all 1024 pixels |
| `core_read_key` | — | a0=ASCII or 0 | non-blocking; converts 'A'..'Z' to lower case |
| `core_wait_key` | — | a0=ASCII | blocks (polls + sleeps 10 ms) |
| `core_lfsr_next` | — | a0=next 16-bit value | updates `rng_state`. **RV32I-only** |
| `core_rand` | a0=n (n≥1) | a0 in [0,n) | lfsr then `remu` |
| `core_seed_rng` | — | — | rng_state = (time ms ^ frame_count) & 0xFFFF, 0 → 0xACE1 |
| `core_time_ms` | — | a0=low 32 bits of ecall 30 | |
| `core_sleep` | a0=ms | — | ecall 32 |

### maze (Phase 2)
| Procedure | In | Out | Notes |
|---|---|---|---|
| `maze_generate` | a0=braid count | — | random perfect maze (DFS backtracker) then braid loops. Uses `core_rand` |
| `maze_place_items` | a0=coins, a1=clocks | — | picks start/exit opposite corners, sets start_x/y, exit_x/y, player_x/y, writes CELL_EXIT, 1 CELL_KEY, coins, clocks |
| `maze_get` | a0=x, a1=y | a0=cell | out of bounds → CELL_WALL |
| `maze_set` | a0=x, a1=y, a2=cell | — | |
| `maze_is_wall` | a0=x, a1=y | a0=1/0 | wall or out of bounds. **RV32I-only** |
| `maze_random_floor` | a0=min Manhattan distance from start | a0=x, a1=y | random CELL_FLOOR cell; after 300 tries ignores the distance |

### render (Phase 3)
| Procedure | In | Out | Notes |
|---|---|---|---|
| `ren_reset` | — | — | clear `seen[]`, forget last positions, set need_full_redraw=1 |
| `ren_frame` | — | — | per-frame incremental draw (reads globals) |
| `ren_full` | — | — | draw all 800 cells |
| `ren_draw_cell` | a0=x, a1=y | — | colour = fog + cell + overlays; sets SEEN_BIT if visible |
| `ren_is_visible` | a0=x, a1=y | a0=1/0 | fog/flare rule |
| `ren_flash` | a0=colour | — | fill maze area, sleep 70 ms, need_full_redraw=1 |
| `ren_wipe` | a0=colour | — | curtain transition over the whole screen (~200 ms) |
| `ren_burst` | a0=x, a1=y, a2=colour | — | sparkle burst at a maze cell (pickups, hits); animated by `ren_frame` |
| `ren_build_in` | — | — | level-start diagonal sweep reveal of the maze (~0.5 s) |

### actors (Phase 4)
| Procedure | In | Out | Notes |
|---|---|---|---|
| `act_init` | — | — | player to start, spawn `enemy_count` enemies (≥10 from start), invuln=0 |
| `act_player_move` | a0=dx, a1=dy | a0=1 moved / 0 blocked | walls, locked exit, pickups, score, sfx, TRAIL_BIT, sets level_won |
| `act_enemies_update` | — | — | steps all enemies every `enemy_period` frames (patrol/chase AI) |
| `act_enemy_at` | a0=x, a1=y | a0=index+1 or 0 | **RV32I-only** (reads enemy_count/x/y) |
| `act_check_hit` | — | a0=1 if a life was lost | ignores while invuln; calls act_lose_life |
| `act_lose_life` | — | — | lives--, hud_dirty, SFX_HIT, ren_flash, respawn at start, invuln |
| `act_add_score` | a0=points | — | clamps to SCORE_MAX, hud_dirty=1 |

### game (Phase 4)
| Procedure | In | Out | Notes |
|---|---|---|---|
| `game_main` | — | never returns | whole program flow (title → levels → end screens) |
| `game_load_level` | — | — | set cur_cfg/cur_theme from `level`, generate maze, items, act_init, ren_reset, timer, flares |
| `game_play_level` | — | a0=RES_* | the main per-frame loop (the "hot loop" for Part 2) |
| `game_update_timer` | — | a0=1 if time ran out | updates time_left_ms, tick sfx |
| `game_load_hiscore` / `game_save_hiscore` | — | — | file `maze_hi.dat` via ecalls 1024/63/64/57; silently ignore errors |

### ui (Phase 5A)
| Procedure | In | Out | Notes |
|---|---|---|---|
| `ui_draw_char` | a0=ASCII, a1=x, a2=y, a3=colour | — | 3×5; supports 0-9 A-Z ! : - space (others = space) |
| `ui_draw_char2x` | same | — | 6×10 |
| `ui_draw_text` | a0=addr of .asciz, a1=x, a2=y, a3=colour | — | 4 px advance |
| `ui_draw_text2x` | same | — | 7 px advance |
| `ui_num_to_digits` | a0=value 0..9999, a1=addr of 4-byte buffer | — | thousands..units by **repeated subtraction**. **RV32I-only** |
| `ui_draw_number` | a0=value, a1=x, a2=y, a3=colour | — | 4 digits, zero-padded |
| `ui_draw_hud` | — | — | rows 0-5, clears hud_dirty |
| `ui_draw_timer_bar` | — | — | row 6 from time_left_ms / time_limit_ms |
| `ui_title_screen` | — | a0 = start level 1..3, or 0 = EXIT | splash, then main menu (PLAY / LEVEL n / HELP / SOUND / EXIT; W/S move, SPACE select, A/D level); plays JNG_TITLE |
| `ui_level_intro` | — | — | blocking ~2 s; LEVEL n + theme name; plays JNG_LEVEL |
| `ui_level_clear` | a0=time bonus, a1=life bonus | — | blocking tally animation, then wait SPACE/ENTER; plays JNG_CLEAR |
| `ui_game_over` | — | a0=1 retry / 0 title | plays JNG_GAMEOVER |
| `ui_victory` | — | — | fireworks until a key; plays JNG_VICTORY |
| `ui_pause_overlay` | — | — | draws PAUSE panel over the maze |

### audio (Phase 5B)
| Procedure | In | Out | Notes |
|---|---|---|---|
| `snd_play` | a0=SFX_* | — | non-blocking (ecall 31); SFX_KEY is a short blocking arpeggio |
| `snd_jingle` | a0=JNG_* | — | blocking (ecall 33) |
| `snd_music_tick` | — | — | call once per frame; background bassline per level, double tempo when time < 25% |
| `snd_toggle_mute` | — | — | flips `muted`, plays SFX_SELECT when un-muting |

Every `snd_` procedure returns at once if `muted` = 1.

---

## 7. Who calls whom

```
main -> game_main
game -> core, maze, act, ren, ui, snd
act  -> core, maze, ren(ren_flash), snd
ren  -> core            (reads enemy_x/y, player_x/y, has_key ... directly from globals)
ui   -> core, snd
maze -> core
snd  -> (ecalls only)
```
Nothing calls `game_` except `main`. There are no cycles.

---

## 8. Build and test

- Full game: `./build.ps1 -Check` builds `build/maze_runner.asm` and assembles it (exit code 0 means OK).
- Your module alone: `./build.ps1 -Real <module> -Entry tests/test_<module>.asm -Out build/test_<module>.asm -Run`. Every other module comes from `stubs/`. A test entry defines `main:` and ends with `li a7,10; ecall`. Print results with ecalls 1 (int), 4 (string) and 11 (char), and set `muted` to 1 before anything that could play sound.
- A **visual** check means: open the built file in RARS, set up the Bitmap Display (unit 8×8, display 256×256, base 0x10040000 heap) and Keyboard MMIO, press Connect, then Run. Agents cannot see the screen, so list the visual checks for the human in your final message.
