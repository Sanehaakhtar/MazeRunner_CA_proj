# PHASE 5: UI screens, HUD & audio (parallel with 2, 3, 4)

**Model:** Sonnet · **Time:** ~60–75 min · **Depends on:** Phase 1 · **Prefixes:** `ui_`, `snd_`

Read `CONTRACT.md`, `src/constants.asm` and `src/globals.asm` only.

> Run this as **two agents**. **5A (UI)** owns `src/ui.asm` and `tests/test_ui.asm`. **5B (Audio)** owns `src/audio.asm` and `tests/test_audio.asm`. 5A calls `snd_jingle` and `snd_play`, which are stubs until 5B lands.

---

## 5A: UI (`src/ui.asm`)

### Goal
Make the game look like a finished product: a pixel font, a 2× title logo, an animated title, a how-to-play page, a HUD with hearts and a draining timer bar, a level intro card, a level-clear score tally, game over, a victory screen with fireworks, and a pause panel.

### Font
Write a private table `ui_font: .half ...` with 59 entries for ASCII 32..90 (index = ch − 32). Each glyph is 3×5 = 15 bits, row-major, and **bit 14 is the top-left pixel** (bit 14 − (row*3+col)). Required characters: space, `!`, `-`, `0-9`, `:` and `A-Z`; all others are 0.
Examples: `'0'` = `XXX/X.X/X.X/X.X/XXX` = `0x7B6F`, `'1'` = `.X./XX./.X./.X./XXX` = `0x2C97`.

- `ui_draw_char`: map lower-case to upper-case. For row 0..4 and col 0..2, if the bit is set, `core_draw_pixel(x+col, y+row, colour)`. The background is transparent.
- `ui_draw_char2x`: the same, but each set bit becomes `core_fill_rect(x+2col, y+2row, 2, 2, colour)`.
- `ui_draw_text` / `ui_draw_text2x`: walk the `.asciz` string with advances of 4 and 7.
- `ui_num_to_digits(a0=v, a1=buf)`: **RV32I-only, no calls, no div.** Subtract 1000 while v ≥ 1000 and count, then do the same with 100 and 10; what remains is the units digit. Store 4 bytes.
- `ui_draw_number(a0=v, a1=x, a2=y, a3=colour)`: `core_fill_rect(x, y, 15, 5, C_BLACK)`, then `ui_num_to_digits`, then draw 4 digits at x, x+4, x+8 and x+12.

### HUD
- `ui_draw_hud`: `core_fill_rect(0,0,32,6,C_BLACK)`; `ui_draw_number(score, 1, 1, C_HUD_TEXT)`; draw 3 hearts at x = 17, 21 and 25 (rows 2..4, shape `X.X / XXX / .X.`) in C_HEART if i < lives, else C_HEART_OFF; draw the level digit at x = 29, y = 1 in `cur_theme[TH_ACCENT]`; then `hud_dirty = 0`.
- `ui_draw_timer_bar`: `len = time_left_ms * 32 / time_limit_ms`, clamped to 0..32 (mul/divu allowed). The colour is C_BAR_OK if time_left·2 ≥ limit, C_BAR_WARN if time_left·4 ≥ limit, else C_BAR_CRIT. When time_left < WARN_TIME_MS and `(frame_count>>3)&1`, draw the whole row in C_BAR_BG (blink). Otherwise pixels 0..len−1 get the colour and the rest get C_BAR_BG.

### Screens
Every screen clears the screen first and is **blocking**. Animation loops run at about 40 ms per frame (`core_sleep`), call `core_read_key`, and **increment `frame_count`** (this seeds the RNG).

| Procedure | Layout / behaviour |
|---|---|
| `ui_title_screen` | `snd_jingle(JNG_TITLE)` once. **Page 1:** "MAZE" 2× at (2,2), each letter a different colour that cycles over time (C_PLAYER, C_KEY, C_COIN, C_EXIT_OPEN); "RUNNER" at (4,14) white; "LUMEN" at (6,20) in C_GOLD; "SPACE" at (6,26) blinking. **Page 2** (switch pages every ~100 frames): "WASD" (8,2), "F:FLARE" (2,8), "P:PAUSE" (2,14), "M:MUTE" (2,20), then "HI" + `high_score` (4,26 and 13,26). **Border runner:** a C_PLAYER dot travels around the outer 1-pixel frame with a 6-pixel fading tail (draw the head, then erase the pixel 6 behind). Exit on SPACE or ENTER (`snd_play(SFX_SELECT)`). `m` calls `snd_toggle_mute`. |
| `ui_level_intro` | Black. "LEVEL" at (6,6) white; the level digit 2× at (13,13) in the accent colour; the theme name from `level_names[level-1]` centred at y=26 (x = (32 − 4·len + 1)/2). Draw a "FOG" hint at (10,1) in dim white if `fog_radius > 0`. `snd_jingle(JNG_LEVEL)`, then `core_sleep(900)`. |
| `ui_level_clear(a0=tb, a1=lb)` | `snd_jingle(JNG_CLEAR)`. "CLEAR!" at (4,2) in the accent colour; "TIME" (1,9) + tb at (17,9); "LIFE" (1,15) + lb at (17,15); "PTS" (1,21) + a number at (17,21) that counts up from score−tb−lb to score in steps of 10, with `snd_play(SFX_TICK)` every 5 steps and a 15 ms sleep per step. Then "SPACE" blinks at (6,27) until SPACE or ENTER. |
| `ui_game_over` | `snd_jingle(JNG_GAMEOVER)`. "GAME" 2× at (2,2) and "OVER" 2× at (2,13) in C_ENEMY; row 26 alternates every ~40 frames between the score (x=9) and "R:RETRY" (2,26), and shows "NEW HI!" if `new_high`. `r` or SPACE returns 1; `q` returns 0. |
| `ui_victory` | `snd_jingle(JNG_VICTORY)`. "YOU" 2× at (6,2), "WIN!" 2× at (2,13) in C_GOLD; the score at (9,26). **Fireworks:** up to 3 bursts, each with a random centre (`core_rand`), a random colour from {C_COIN, C_KEY, C_PLAYER, C_EXIT_OPEN}, and a radius growing 0..4 that draws 8 pixels (±r on the axes and diagonals) and erases the previous ring. Redraw the text every frame on top. Exit on any key. |
| `ui_pause_overlay` | `core_fill_rect(4,14,24,9,C_PANEL)`, a 1-px accent border, "PAUSE" at (6,17) white. Nothing else fits. |

### Test: `tests/test_ui.asm` (headless + visual)
1. `ui_num_to_digits(4071, buf)` → 4,0,7,1, and `0` → 0,0,0,0. Print `DIGITS PASS`.
2. Print every glyph in ASCII art (`#` and `.`, 5 lines each) for "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ!:-" so the human (or you) can read the output and confirm the font is right. **Read the output yourself and fix any glyph that looks wrong.**
3. Draw the HUD with score = 1234, lives = 2, level = 2, cur_theme = theme_tbl+24, time_left = 30000 and time_limit = 80000. Assert that pixel (17,3) = C_HEART and pixel (25,3) = C_HEART_OFF. Print `HUD PASS`.
4. Exit. Add a constant `UT_DEMO`; when it is 1, the test instead runs title → intro → clear → game over → victory, one after another, for a visual check.

---

## 5B: Audio (`src/audio.asm`)

### Goal
Chiptune feel using RARS MIDI. `ecall 31` is asynchronous and `ecall 33` is synchronous, with `a0` = pitch, `a1` = ms, `a2` = instrument (0–127, General MIDI) and `a3` = volume.

### Procedures
- Every procedure starts by returning at once if `muted` = 1.
- `snd_play(a0=id)` uses a private table of 4 words per SFX id (pitch, ms, instrument, volume), indexed by id. Suggested values:
  - STEP (96, 20, 115, 25)
  - BUMP (40, 80, 117, 70)
  - COIN: two calls, (84, 90, 80, 90) and (91, 140, 80, 80)
  - LOCKED (46, 150, 30, 90)
  - CLOCK (88, 300, 14, 90)
  - HIT (36, 400, 118, 127)
  - FLARE (100, 500, 98, 100)
  - TICK (100, 30, 115, 90)
  - SELECT (79, 60, 80, 90)
  - KEY is a **blocking** arpeggio with ecall 33: 72, 76, 79, 84 at 45 ms each, instrument 9 (glockenspiel), volume 110.
- `snd_jingle(a0=id)`: each jingle is a private table of (pitch, ms) byte/halfword pairs ending in 0, plus an instrument per jingle. Play the pairs with ecall 33 (pitch 0 = rest, which means `core_sleep(ms)`). Compose these:
  - TITLE: a rising minor arpeggio, 8 notes, about 1.2 s, instrument 81
  - LEVEL: 4 notes, about 0.6 s, instrument 11
  - CLEAR: a major arpeggio and a high octave, about 0.8 s, instrument 9
  - GAMEOVER: 4 slow descending notes, about 1.4 s, instrument 19
  - VICTORY: an 8–10 note fanfare, about 1.6 s, instrument 61
- `snd_music_tick()`: private `snd_step` and `snd_timer`. A step lasts 8, 7 or 6 frames for levels 1, 2 and 3, and **half that when `time_left_ms·4 < time_limit_ms`** (panic tempo). On each step, play `bass[level][snd_step & 15]` with ecall 31 (instrument 38, volume 60, ms = step·30), skipping 0 entries. Write a 16-byte bass pattern for each level:
  - GLADE: calm, in C minor
  - FROST: sparse and eerie, in A minor
  - INFERNO: driving, in E phrygian

  Optional extra: on steps 0 and 8, play a quiet lead note an octave higher with instrument 81.
- `snd_toggle_mute()`: `muted ^= 1`. If the new value is 0, play SFX_SELECT.

### Test: `tests/test_audio.asm` (needs RARS **GUI** for sound; headless only proves nothing crashes)
Run every SFX with a 300 ms sleep between them, then every jingle, then 200 frames of `snd_music_tick` for level 1 with a 30 ms sleep. Then set `muted` = 1, call `snd_play(SFX_COIN)` and confirm it returns at once. Print `AUDIO DONE`.

---

## Definition of Done (both)
- [ ] 5A: `DIGITS PASS` and `HUD PASS`, and the font art is checked letter by letter.
- [ ] 5B: `AUDIO DONE` headless with no simulation error.
- [ ] `./build.ps1 -Real ui -Out build/chk_ui.asm -Check` and `./build.ps1 -Real audio -Out build/chk_audio.asm -Check` both print `RARS OK`.
- [ ] The final message lists the visual and audio checks for the human (UT_DEMO=1; run test_audio in the RARS GUI).
