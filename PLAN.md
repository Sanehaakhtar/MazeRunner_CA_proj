# MAZE RUNNER: LUMEN — Master Plan

**Course:** CS-339 Computer Architecture semester project (RISC-V, RARS 1.6 + Ripes) · **Deadline:** 25 Dec 2026

## The pitch: why ours won't look like everyone else's

Most groups will hard-code one maze, move a dot around with WASD and call it done. Ours is a complete arcade game:

| # | Feature | Why it stands out |
|---|---|---|
| 1 | **Procedurally generated mazes.** The LFSR drives a depth-first-search backtracker, then "braiding" adds loops. | Every run is a new maze, and it's a real algorithm on an array (the PDF wants an array and the LFSR; we use both seriously) |
| 2 | **Torch fog of war.** Levels 2–3 light only a circle around you, and seen areas stay as a dim memory map. | Looks atmospheric; almost nobody does this |
| 3 | **Breadcrumb trail** of where you've walked | Helps in the fog and looks good |
| 4 | **Sentinel enemies** that patrol and chase when you're close | Real AI, real tension, and lives that matter |
| 5 | **Key → locked exit**, coins, and time-clock pickups | Gives the player goals, not just "reach the corner" |
| 6 | **3 themed levels**: GLADE (green), FROST (blue, fog), INFERNO (red, fast) | Clear difficulty curve; the PDF asks for 2 |
| 7 | **Flare ability** (F) lights the whole maze for 1.5 s, once per level | A strategic choice |
| 8 | **Chiptune audio** through RARS MIDI: SFX, jingles, a per-level bassline that **doubles tempo when time is low** | Very few groups will have sound |
| 9 | **Full UI**: pixel font, 2× logo, animated title with a border runner, how-to page, HUD hearts, draining 3-colour timer bar, level cards, score tally, game over, victory fireworks, pause | Looks like a product, not a lab |
| 10 | **Persistent high score** saved to `maze_hi.dat` | Survives restarts |
| 11 | **Incremental renderer**: only changed cells are redrawn | Smooth in RARS, and good material for the Part 2 analysis |

The PDF's must-haves are all covered: main loop, ≥4 procedures, stack saving, arrays, LFSR, score, game over, restart, procedure headers, WASD, timer, ≥2 levels. See the map in Phase 6.

---

## What's already done (by this plan)
- `CONTRACT.md` holds every rule, API, memory layout and convention. It's the reason the agents can work in parallel without integration problems.
- `src/constants.asm` and `src/globals.asm` hold the shared constants and game state, already written. Agents never change them during phases 2–5.
- `build.ps1` concatenates all the modules into one `build/maze_runner.asm`. It can swap in stubs so each agent tests only its own module, and it runs RARS headless to check.
- `phases/PHASE-1..7-*.md` are the detailed briefs, one per phase, each with a Definition of Done.

## Phase map

```
           ┌──────────── PHASE 1 Foundation (core + stubs) ───────────┐   ~35 min
           │                                                          │
   ┌───────┼──────────────┬───────────────────┬───────────────────────┤  PARALLEL ~60-90 min
PHASE 2   PHASE 3        PHASE 4             PHASE 5A        PHASE 5B
maze      render+fog+FX  actors + game loop  UI/HUD/screens  audio
   └───────┴──────────────┴─────────┬─────────┴───────────────────────┘
                                    ▼
                    PHASE 6 Integration + playtest + polish                ~60-120 min
                                    ▼
             PHASE 7A Part 2 hot loop  ∥  PHASE 7B Part 3 Ripes            ~60 min
                                    ▼
                         PHASE 7C report (.docx)                           ~30 min
```

| Phase | What | Agent | Owns files |
|---|---|---|---|
| 1 | core (pixels, keys, LFSR, time), stubs, entry | Sonnet | main, core, stubs/* |
| 2 | maze generation, items, queries | Sonnet | maze.asm |
| 3 | renderer, fog, trail, animation, flash/wipe | Sonnet | render.asm |
| 4 | player, enemies AI, lives, game loop, timer, levels, high score | Sonnet (or split 4A/4B) | actors.asm, game.asm |
| 5A | font, HUD, all screens | Sonnet | ui.asm |
| 5B | SFX, jingles, music | Sonnet | audio.asm |
| 6 | integration, playtest, tuning, submission folder | Opus (or Sonnet) | everything |
| 7 | Part 2 + Part 3 analysis, optimisation, report | Sonnet | analysis/, ripes/, report/ |

**Total wall-clock: about 5–7 hours**, most of it waiting on parallel agents and your playtesting.

---

## How to run it

### 0. One-time setup (you, 5 min)
1. Install **Java 17+** (for example Eclipse Temurin). Java isn't installed on this machine right now, and RARS needs it.
2. Download `rars1_6.jar` (the link is in the PDF) and save it as `tools/rars1_6.jar`.
3. Open this folder as the project in Claude Code.

### 1. Phase 1, a single agent
Paste this into a session:
> You are the Phase 1 agent. Read `CONTRACT.md` and `phases/PHASE-1-foundation.md` and complete that phase exactly. Follow the agent rules in CONTRACT §1. Use the Sonnet model.

Wait for its Definition of Done (both PASS lines plus `RARS OK`).

### 2. Phases 2–5, in parallel
Paste this into **one** session. It fans out to subagents, which keeps token use low because each one reads only its own brief:
> Spawn 5 subagents in parallel, all on model sonnet. Each gets this prompt, with X replaced: "You are the Phase X agent. Read `CONTRACT.md` and `phases/<file>` and do ONLY your part (X). Write only the files your phase owns. Test with build.ps1 using -Real <your module> so you never build other agents' files. Final message ≤10 lines."
> X = 2 (PHASE-2-maze.md) · 3 (PHASE-3-render.md) · 4 (PHASE-4-gameplay.md) · 5A (PHASE-5-ui-audio.md, the 5A section) · 5B (PHASE-5-ui-audio.md, the 5B section).
> When all five finish, give me a 10-line summary and the list of visual checks I should do.

You can also open 5 separate sessions with one prompt each; the effect is the same.

### 3. Phase 6, a single agent
> You are the Phase 6 integrator. Read `CONTRACT.md` and `phases/PHASE-6-integration.md`. Do step 1, then wait for my playtest results.

Play the 13-item checklist in RARS and paste back what failed. Repeat until everything passes.

### 4. Phase 7: two agents in parallel, then the report
> Spawn 2 sonnet subagents in parallel: one does 7A and one does 7B of `phases/PHASE-7-analysis-report.md`, both after reading CONTRACT.md. Tell me exactly which screenshots and numbers you need from me.

Then:
> Do 7C: write the report and convert it to .docx.

---

## RARS settings (needed for every visual check)
- **Tools → Bitmap Display:** unit width/height **8**, display width/height **256**, base address **0x10040000 (heap)**, then **Connect to Program**.
- **Tools → Keyboard and Display MMIO Simulator:** **Connect to Program**. Click into its *lower* text box and type there while you play.
- **Run speed slider:** max. Assemble (F3), then Run (F5).
- Controls: **WASD** move · **F** flare · **P** pause · **M** mute · **R** restart · **Q** menu · **SPACE** start/continue.

## Risks already designed out
| Risk | How the plan avoids it |
|---|---|
| Agents clash on labels or registers | Module prefixes, the standard ABI, global state in memory only, and the CONTRACT |
| One agent's broken file blocks another | `build.ps1 -Real <module>` builds against stubs |
| `.include` path problems in RARS | No includes: one concatenated file, which is also the single submission file |
| Part 3 routines use `mul`/`ecall` | Four routines are declared RV32I-only from day one |
| No "before" code for the optimisation | Phase 6 freezes a baseline; Phase 7 optimises and measures |
| Game too slow in RARS | Incremental renderer with dirty cells; a full redraw only when flagged |
| Agents can't see the screen | Headless tests read display memory back; humans do the short visual checklists |
