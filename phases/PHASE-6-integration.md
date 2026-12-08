# PHASE 6: Integration, playtest & polish (sequential, after 2–5)

**Model:** Opus if available (debugging across modules), otherwise Sonnet · **Time:** ~60–120 min · **Depends on:** phases 2, 3, 4, 5

You are the **integrator**. You may edit any file, including `constants.asm` and `globals.asm` for tuning. Read `CONTRACT.md` first. Read a module's source only when you are chasing a specific bug in it.

## Step 1: Assemble the real thing (agent)
1. `./build.ps1 -Check`. Fix any assembly errors. Expected kinds: duplicate labels (rename with the module prefix), a branch out of range (invert the branch and use `j`), a missing API label (copy the signature from CONTRACT §6).
2. Rerun every module test: `test_maze`, `test_render`, `test_actors` and `test_ui` with `-Real all`. Everything must still PASS.
3. **Static audit.** Grep each `src/*.asm` and fix what you find:
   - Every procedure header has Inputs, Outputs and Changes.
   - Every procedure that does a `jal` saves `ra`.
   - No `t` register is used after a `jal` without being reloaded. Look especially at loops that call `core_rand`, `maze_get` or `ren_draw_cell`.
   - `sp` is balanced: every `addi sp,sp,-N` has a matching `+N` on **every** return path.
   - The four RV32I-only routines contain no `mul`, `div`, `rem`, `ecall` or `jal`.

## Step 2: Human playtest (the user does this, about 15 min)
Open `build/maze_runner.asm` in RARS. Set up the Bitmap Display (unit 8, display 256, base 0x10040000 heap, Connect) and Keyboard MMIO (Connect), with the speed slider at max. Click into the keyboard box, then go through this checklist and tell the agent what fails:

| # | Check |
|---|---|
| 1 | Title animates, plays its jingle, switches pages, and SPACE starts the game |
| 2 | Level 1 intro shows "LEVEL 1 GLADE" |
| 3 | The maze is different on every new game; walls block movement (bump sound) |
| 4 | Coins: +10 and a chime; the key: +50 and the exit turns pulsing green; the exit is locked before the key |
| 5 | The enemy patrols and chases when near; touching it gives a red flash, −1 heart, respawn at start and blinking |
| 6 | The timer bar drains with green, yellow and red stages, blinks and ticks in the last 10 s; time-out costs a life |
| 7 | Level clear: shutter wipe, then the tally counts up |
| 8 | Level 2: fog torch, dim memory of seen cells, trail, F flare lights everything for about 1.5 s (once per level), clock pickup adds time |
| 9 | Level 3: red theme, faster enemies, panic music when time < 25 % |
| 10 | P pauses (the timer stops), M mutes, R restarts, Q goes to the title |
| 11 | Losing all lives gives GAME OVER, and R retries; winning level 3 gives YOU WIN with fireworks |
| 12 | The high score shows on the title and survives a RARS restart (`maze_hi.dat`) |
| 13 | Movement feels responsive (no lag of more than about 100 ms per keypress) |

## Step 3: Fix, tune, polish (agent)
- **Lag:** check that `ren_frame` only does a full redraw when the flag is set, and that the animation scan runs only every ANIM_PERIOD frames. If it is still slow, lower the ANIM scan frequency or raise FRAME_MS to 40.
- **Difficulty:** tune only the `level_cfg` numbers. Targets: L1 is winnable by a first-timer, L2 is tense, and L3 is hard but fair (about 60–70 % of the time used on a good run).
- **Enemy spawn fairness:** if an enemy can reach the start within 2 s, raise the minimum spawn distance in `act_init` to 14.
- Don't add new features here unless all 13 checks pass. If time allows, an optional pick is one extra life at a level clear (`lives < MAX_LIVES`).

## Step 4: Freeze for submission
1. `./build.ps1 -Check`, then copy `build/maze_runner.asm` to `submission/maze_runner.asm`, the single file the course requires.
2. Write `submission/HOW_TO_RUN.txt`: the RARS settings and controls (copy them from README).
3. Write `submission/REQUIREMENTS_MAP.md`, a table mapping each PDF requirement to where it is met (procedure name / label):

| PDF requirement | Where |
|---|---|
| Main loop: input → update → draw → wait (ecall 32) | `game_play_level` |
| ≥ 4 procedures with jal/ret | all modules (list about 10) |
| Procedure saving registers on the stack | `core_fill_rect`, `maze_generate`, `act_enemies_update` |
| Array in memory | `maze`, `seen`, `enemy_x/y`, `maze_stack` |
| Random behaviour with LFSR | `core_lfsr_next` → maze generation, enemy AI, item placement |
| Score / game over / restart | `act_add_score`, `RES_DEAD` → `ui_game_over`, R key |
| Maze as array, WASD, timer, ≥ 2 levels | `maze[]`, `game_play_level`, `game_update_timer`, 3 levels |
| Procedure headers | every procedure |

## Definition of Done
- [ ] All 13 playtest checks pass, confirmed by the human.
- [ ] `submission/` contains `maze_runner.asm`, `HOW_TO_RUN.txt` and `REQUIREMENTS_MAP.md`.
- [ ] Commit or zip a copy: this is the "before optimisation" baseline that Phase 7 measures.
