# PHASE 1: Foundation (sequential, must finish first)

**Model:** Sonnet · **Time:** ~30–40 min · **Depends on:** nothing · **Unblocks:** phases 2–5

Read `CONTRACT.md`, `src/constants.asm` and `src/globals.asm` first. Don't read anything else.

## Human prerequisites (do these before starting the agent)
1. Install Java 17 or newer (for example Eclipse Temurin JRE), then check that `java -version` works in a new terminal.
2. Download `rars1_6.jar` from https://github.com/TheThirdOne/rars/releases/tag/v1.6 and save it as `tools/rars1_6.jar`.

## Goal
Make the whole project assemble from minute one. Phase 1 writes the real `core` module, a stub for every other module, and the entry point. After this phase, four agents can work in parallel without ever seeing each other's code.

## Files you own
`src/main.asm`, `src/core.asm`, `stubs/{maze,render,actors,game,ui,audio}.asm`, `src/{maze,render,actors,game,ui,audio}.asm` (initial copies of the stubs), `tests/test_core.asm`, `README.md`.

## Tasks

### 1. `src/main.asm`
```asm
.text
.globl main
# main: program entry. Inputs: none. Outputs: none. Changes: everything (never returns normally)
main:
    jal  game_main
    li   a7, 10
    ecall
```

### 2. `src/core.asm`: implement every `core_` procedure in CONTRACT §6
- `core_draw_pixel`: the PDF starter code (`slli` by 5 for ×32, `slli` by 2 for ×4). It changes only t0 and t1.
- `core_fill_rect`: nested loops over h rows and w columns, calling `core_draw_pixel`. Keep x, y, w, h and the colour in `s` registers saved on the stack. This is a "saves registers on the stack" example for the report.
- `core_clear_screen`: a single loop that stores the colour into 1024 words from DISPLAY onward. Don't call draw_pixel here; this way is faster.
- `core_read_key`: the PDF starter code, plus: if 'A' ≤ a0 ≤ 'Z', add 32.
- `core_wait_key`: loop { `core_read_key`; if non-zero return; `core_sleep(10)` }.
- `core_lfsr_next`: load `rng_state`, run the PDF LFSR step (`andi`/`srli`/`xor 0xB400`), store the result back, and return it in a0. **RV32I-only**: no `mul`, no `ecall`, no calls.
- `core_rand(a0=n)`: save n, call `core_lfsr_next`, return `remu a0, a0, n`.
- `core_seed_rng`: `core_time_ms`, XOR with `frame_count`, AND with 0xFFFF. If the result is 0, use 0xACE1. Store it in `rng_state`.
- `core_time_ms`: `li a7,30; ecall` (the low word is in a0).
- `core_sleep(a0)`: `li a7,32; ecall`.

Every procedure gets the mandatory header from CONTRACT §4.

### 3. Stubs: `stubs/<m>.asm` for maze, render, actors, game, ui, audio
For **every** procedure of that module listed in CONTRACT §6, write a label with a one-line header `# STUB <name>`, then `li a0, 0` and `ret`. Exceptions:
- `maze_random_floor` returns `a0 = 1`, `a1 = 1`.
- `game_play_level` returns `li a0, 4` (RES_QUIT).
- `game_main` just does `ret`.

Each stub file starts with `.text`. Then copy each stub to `src/<m>.asm` as well. Those copies are the placeholders that phases 2–5 overwrite.

### 4. `tests/test_core.asm`
It defines `main:` and must:
1. Print the first 5 values of `core_lfsr_next` starting from 0xACE1, separated by spaces (ecall 1 and ecall 11). Print 10 results of `core_rand(10)` and check that all are in 0..9; print `PASS` or `FAIL`.
2. Draw a test pattern: `core_clear_screen(0x000000)`, a 32-pixel colour gradient on row 0 (colour = x << 19), and `core_fill_rect(4, 8, 24, 16, 0x2962FF)`.
3. Read back the word at `DISPLAY + ((10*32)+10)*4`, which should be 0x2962FF. Print `PASS`/`FAIL`.
4. `li a7, 10; ecall`.

### 5. `README.md` (short)
How to build (`./build.ps1`), how to set up RARS (Bitmap Display: unit 8×8, display 256×256, base 0x10040000 (heap); Tools → Keyboard and Display MMIO Simulator → Connect; click inside its lower text box to type), the controls (WASD move, F flare, P pause, M mute, R restart, Q menu), and the note "Run speed slider at max".

## Definition of Done
- [ ] `./build.ps1 -Check` prints `RARS OK` (full game with all stub placeholders).
- [ ] `./build.ps1 -Real none -Entry tests/test_core.asm -Out build/test_core.asm -Run` prints both `PASS` lines.
- [ ] Final message lists the visual check for the human: open `build/test_core.asm` in RARS, connect the bitmap display, run it, and see a gradient row plus a blue rectangle.
