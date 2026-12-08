# PHASE 7: Optimisation, analysis & report (PDF Parts 2 + 3)

**Model:** Sonnet · **Time:** ~90–120 min · **Depends on:** Phase 6 · **Parallel:** 7A ∥ 7B, then 7C

Read `CONTRACT.md` and this file. Then read only the procedures you analyse: `game_play_level`, and the four RV32I-only routines `core_lfsr_next`, `maze_is_wall`, `act_enemy_at` and `ui_num_to_digits`.

Branch penalty = **2**. Load-use penalty = **1**. Use the PDF formula:
`CPI = 1 + (loads followed by a dependent instr / N) × 1 + (taken branches+jumps / N) × 2`

---

## 7A: Part 2: hot loop (`analysis/`)

1. **Human:** run the game in RARS. Open Tools → Instruction Statistics → Connect to Program, play for about 30 s, and **screenshot** it. Paste the 5 percentages (ALU, load, store, branch, jump) to the agent.
2. **Agent:** copy the `game_play_level` loop body (from `LOOP:` to `j LOOP`) to `analysis/hotloop_before.asm`. Annotate **every** instruction with its class (ALU, LOAD, STORE, BRANCH, JUMP). Mark `# HAZARD load-use` and `# TAKEN` on the **common path**: no key pressed, nothing happens this frame.
3. Compute N, the hazard count and the taken count, then CPI_before, in a table.
4. **Optimise** (`analysis/hotloop_after.asm`), and explain each change in one line:
   - Test `beqz k, NO_KEY` first, so a frame with no key skips the whole compare chain with one branch. Arrange the code so the common path **falls through** (a not-taken branch costs 0).
   - Fill each load-use slot with an independent instruction (for example, load the next global while waiting on the previous one).
   - Inline the tiny per-frame work: the `flare_frames`/`invuln_frames` decrements, and `core_read_key`'s MMIO poll. Each inlining removes a `jal` and a `ret` (2 taken jumps).
   - Combine the `lives == 0` / `level_won` checks so one load feeds both.
5. Compute CPI_after and the improvement: `(CPI_before − CPI_after) / CPI_before × 100`. Also compare the cycle counts, N × CPI, because fewer instructions is a win too.
6. **Port the optimised loop into `src/game.asm`.** Run `./build.ps1 -Check`, then have the human replay level 1 for a sanity check.
7. Write `analysis/part2.md`, with the screenshot placeholder, the percentages, "**ALU is highest because…**" (address arithmetic `slli`/`add` for `(y<<5)+x`, loop counters, colour selection in the renderer), the before/after code, both CPIs, the % improvement, and the most common instruction (likely `addi`/`add`) and its purpose.

## 7B: Part 3: RIPES engine routines (`ripes/`)

Routines: **R1 `ui_num_to_digits`** (score to decimal by repeated subtraction) and **R2 `act_enemy_at`** (collision detection against the enemy arrays). Optionally add **R3 `maze_is_wall`**.

1. `ripes/engine_before.s` is a standalone program with **no `.eqv`, `ecall`, `mul`, `div` or `rem`**, and only plain `.data`/`.text`/`.word`/`.byte`. It contains:
   - `.data` inputs: values `0, 7, 59, 4071, 9999`; 4 enemies at (3,4), (10,2), (7,7), (20,15) with `enemy_count` = 4; query points (7,7), (1,1), (20,15) and (3,5).
   - `.data` output slots: `digits_out: .space 20` and `hit_out: .space 16`.
   - `.text`: `main` loops over the inputs, calls R1 and R2 with `jal`, stores the results, and then simply **ends** (it falls off the end, so no ecall is needed: RARS and Ripes both stop).
   - Copies of R1 and R2 exactly as they appear in `src/`. Rename the global labels if needed.
2. **Ground truth in RARS (agent):**
   `java -jar tools/rars1_6.jar nc ic dump .data HexText ripes/out_before.txt ripes/engine_before.s`
   This records the instruction count (`ic`) and the output memory. Check by hand that the outputs are right: digits 0000, 0007, 0059, 4071, 9999 and hits 3, 0, 4, 0.
3. **Theoretical CPI** for each routine: trace the dynamic instruction stream for the fixed inputs, then count the load-use hazards and the taken branches/jumps. Put a table in `ripes/part3.md`.
4. **Human:** go to https://ripes.dk, choose Processor → "5-stage processor" (the RV32I one with forwarding and hazard detection), paste `engine_before.s` into the Editor, run it to the end, and **screenshot** the cycles, instructions and CPI panel. Then check that the data memory matches `out_before.txt`. The address bases differ: RARS uses 0x10010000 and Ripes uses 0x10000000, but the values must be the same.
5. **Optimise** into `ripes/engine_after.s`:
   - R2: **fully unroll** for 4 enemies and hoist the 8 loads to the top, so the loads are spaced away from their uses. The comparisons fall through when there is no match.
   - R1: reorder so the `lw`/`bltu` pairs never stall. Keep subtracting with an `addi` placed between the compare and its use, or use a compare-and-subtract chain with fewer taken branches.
   - (R3) Do the bounds check with `sltu` and `or` and a single branch instead of 4 branches.
6. Get the RARS ground truth again (`out_after.txt`). It **must be byte-identical** to `out_before.txt` (`fc /b` or `Compare-Object`). The human then runs it in Ripes and takes a screenshot.
7. Fill in `ripes/part3.md` with theoretical vs measured CPI before and after, the % improvement, and what was done and why it works on a 5-stage pipeline.
8. Port the optimised R1/R2/R3 back into `src/` (same API), rebuild, and let the human play once more.

## 7C: Report (`report/REPORT.md` → .docx/PDF)
Sections:
1. Cover: course, project title "MAZE RUNNER: LUMEN", and a **group table** (Name | Reg. No | Role in Team) with placeholders the human fills in.
2. Game overview and controls.
3. Unique features (the list in PLAN.md).
4. Architecture: module diagram, call graph, memory layout (maze/seen arrays, globals) and screen layout.
5. Key algorithms: LFSR, DFS maze generation + braiding, fog-of-war visibility, enemy patrol/chase AI, incremental rendering, timer, high-score file.
6. Requirements map (copy `submission/REQUIREMENTS_MAP.md`).
7. Screenshots: placeholders such as `![title](screens/01_title.png)` for the list below.
8. Part 2 (from `analysis/part2.md`).
9. Part 3 (from `ripes/part3.md`).
10. Conclusion and contribution table.

**Screenshot checklist for the human** (save to `report/screens/`):
- 01 title page 1
- 02 title page 2 (controls)
- 03 level 1 gameplay
- 04 level 2 fog
- 05 flare active
- 06 level 3
- 07 level-clear tally
- 08 game over
- 09 victory with fireworks
- 10 Instruction Statistics
- 11 Ripes before
- 12 Ripes after
- 13 RARS vs Ripes memory match

Finally, convert the report to `.docx` (or PDF) with the agent's docx skill or pandoc if it is available.

## Definition of Done
- [ ] `analysis/part2.md` and `ripes/part3.md` have no TODO numbers left; all numbers come from real runs or traced counts.
- [ ] The optimised code is in `src/`, `./build.ps1 -Check` passes, the game still plays, and `submission/maze_runner.asm` has been refreshed.
- [ ] `report/REPORT.md` (and .docx/PDF) is complete except the human-only items: names and screenshots.
