# PHASE 3: Renderer, fog of war & visual FX (parallel with 2, 4, 5)

**Model:** Sonnet · **Time:** ~60 min · **Depends on:** Phase 1 · **Prefix:** `ren_`

Read `CONTRACT.md`, `src/constants.asm` and `src/globals.asm` only.

## Goal
Make the maze look great and run fast.
- **Torch fog of war:** on levels with `fog_radius > 0`, only a circle around the player is lit. Cells the player has already seen stay visible in **dim** colours, which works as a memory map.
- **Breadcrumb trail:** floor the player walked on is drawn in the theme's trail colour.
- **Animated pickups:** coins sparkle, the key pulses, and the exit pulses green once unlocked.
- **Actors:** the player pulses cyan and blinks while invulnerable. Enemies flicker red/magenta and are visible only inside the light.
- **FX:** a red hit flash and a shutter wipe between screens.
- **Incremental redraw:** only cells that changed are redrawn each frame, so the game stays smooth in RARS.

## Files you own
`src/render.asm` (replace the stub and keep every API label), `tests/test_render.asm`.

## Private data
```asm
.data
ren_lpx:  .word -1          # last drawn player position
ren_lpy:  .word -1
ren_lex:  .word 0,0,0,0     # last drawn enemy positions
ren_ley:  .word 0,0,0,0
.text
```

## Algorithms

### `ren_is_visible(a0=x, a1=y)` returns 1/0
```
if fog_radius == 0 or flare_frames > 0: return 1
dx = x - player_x; dy = y - player_y; r = fog_radius
if |dx| > r or |dy| > r: return 0
return (dx*dx + dy*dy <= r*r + r)      # mul is allowed here; it gives a round torch
```

### `ren_draw_cell(a0=x, a1=y)`
Let `th` be the address in `cur_theme`, `idx = (y<<5)+x`, `c = maze[idx]`, `s = seen[idx]`, and `ph = frame_count >> 2` (animation phase).
```
if ren_is_visible(x,y):
    if !(s & SEEN_BIT): seen[idx] = s | SEEN_BIT
    colour by c:
      WALL  -> th.wall
      FLOOR -> (s & TRAIL_BIT) ? th.trail : th.floor
      COIN  -> ((ph + x + y) & 1) ? C_COIN2 : C_COIN
      KEY   -> (ph & 1) ? C_KEY2 : C_KEY
      CLOCK -> (ph & 1) ? C_CLOCK2 : C_CLOCK
      EXIT  -> has_key ? ((ph & 1) ? C_EXIT_OPEN2 : C_EXIT_OPEN) : C_EXIT_LOCKED
    overlay enemy:  if any i < enemy_count has (enemy_x[i],enemy_y[i]) == (x,y):
                       colour = ((frame_count>>1) & 1) ? C_ENEMY2 : C_ENEMY
    overlay player: if (player_x,player_y) == (x,y):
                       if invuln_frames > 0 and ((frame_count>>1) & 1): keep the colour (blink off)
                       else colour = ((frame_count>>3) & 1) ? C_PLAYER2 : C_PLAYER
elif s & SEEN_BIT:
    colour = (c == WALL) ? th.wall_dim : (c == EXIT) ? C_EXIT_DIM : th.floor_dim
else:
    colour = C_BLACK
core_draw_pixel(x, y + MAZE_TOP, colour)
```
Read the enemy arrays **directly from globals**. Don't call `act_enemy_at`.

### `ren_frame()`, called once per frame by the game
```
if need_full_redraw: ren_full(); need_full_redraw = 0; remember player+enemy positions; return
R = (fog_radius > 0 and flare_frames == 0) ? fog_radius + 1 : 1
if (player_x,player_y) != (ren_lpx,ren_lpy):
    ren_window(ren_lpx, ren_lpy, R); ren_window(player_x, player_y, R)
else:
    ren_draw_cell(player_x, player_y)                    # pulse / blink
for i < enemy_count:
    ren_draw_cell(ren_lex[i], ren_ley[i]); ren_draw_cell(enemy_x[i], enemy_y[i]); save
if (frame_count & (ANIM_PERIOD-1)) == 0:
    for idx in 0..799: if maze[idx] in {COIN,KEY,CLOCK,EXIT}: ren_draw_cell(idx&31, idx>>5)
save ren_lpx/ren_lpy
```
`ren_window(cx, cy, R)` is a private helper that draws every cell with |dx| ≤ R and |dy| ≤ R, clamped to x 0..31 and y 0..24.

### Others
- `ren_full`: call `ren_draw_cell` for all 800 cells.
- `ren_reset`: zero all 800 bytes of `seen`, set `ren_lpx = -1`, and set `need_full_redraw = 1`.
- `ren_flash(a0=colour)`: `core_fill_rect(0, MAZE_TOP, 32, 25, colour)`, `core_sleep(70)`, `need_full_redraw = 1`.
- `ren_wipe(a0=colour)`: for i = 0..15, fill row i and row 31-i (`core_fill_rect(0,i,32,1,c)` twice) and `core_sleep(12)`. This closes like a shutter in about 200 ms.

## Test: `tests/test_render.asm`
Build and run it with `./build.ps1 -Real render -Entry tests/test_render.asm -Out build/test_render.asm -Run`.

Phase 2 may not be finished yet, so the test builds its own maze:
1. Fill `maze` with FLOOR. Make the border walls (x=0, x≥30, y=0, y=24) and pillars at every even (x,y). Put a COIN at (3,3), KEY at (5,5), CLOCK at (7,3) and EXIT at (29,23). Set player = (1,1), `enemy_count` = 1, enemy = (3,1), `cur_theme` = `theme_tbl` (GLADE) and `fog_radius` = 0.
2. `ren_reset`, then `ren_frame`. Read the display memory back and **assert**:
   - pixel (0, 7) == GLADE wall 0x2E7D32
   - pixel (1, 8) ∈ {C_PLAYER, C_PLAYER2}
   - pixel (3, 8) ∈ {C_ENEMY, C_ENEMY2}
   - pixel (29, 30) == C_EXIT_LOCKED
3. Fog test: `cur_theme` = theme_tbl+24 (FROST), `fog_radius` = 3, `ren_reset`, `ren_frame`. Assert pixel (20, 7+20) == 0 (never seen) and that pixel (2, 8) is not 0 (lit).
4. Move player to (3,1), increment `frame_count`, `ren_frame`. Assert pixel (1,8) is now FROST floor_dim **or** floor (it was seen) and not 0.
5. Print `RENDER PASS` or the first `FAIL <n>`, then exit.
6. Add a constant `.eqv TR_DEMO 0` at the top. When it is set to 1, skip the asserts and run an interactive loop instead (`core_read_key`, then WASD moves the player if the target cell is not a wall, `frame_count++`, `ren_frame`, `core_sleep(30)`) so the human can look at the fog and animations.

## Definition of Done
- [ ] `RENDER PASS` in headless mode.
- [ ] `./build.ps1 -Real render -Out build/chk_render.asm -Check` prints `RARS OK`.
- [ ] The final message tells the human how to view the demo: set TR_DEMO to 1, build, open in RARS, connect the bitmap display and keyboard, and run.
