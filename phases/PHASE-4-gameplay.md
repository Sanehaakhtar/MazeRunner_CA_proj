# PHASE 4: Gameplay: player, enemies, game loop (parallel with 2, 3, 5)

**Model:** Sonnet · **Time:** ~75–90 min · **Depends on:** Phase 1 · **Prefixes:** `act_`, `game_`

Read `CONTRACT.md`, `src/constants.asm` and `src/globals.asm` only. Call other modules **only** through the APIs in CONTRACT §6. During this phase they are stubs that return 0, which is fine.

> Optional split across two agents: **4A** writes `actors.asm` and its test; **4B** writes `game.asm`. They share no files.

## Goal
Write the actual game rules: moving, collecting, the locked exit, enemy AI, lives, the countdown timer, pause/flare/mute/restart, level progression, the win and lose flow, and a high score saved to disk.

## Files you own
`src/actors.asm`, `src/game.asm`, `tests/test_actors.asm`.

---

## A. `src/actors.asm`

### `act_init()`
```
player_x,y = start_x,y; has_key = 0; level_won = 0; invuln_frames = 0
cfg = cur_cfg; enemy_count = cfg[LC_ENEMIES]; enemy_period = cfg[LC_EPERIOD]; enemy_timer = 0
for i < enemy_count: (x,y) = maze_random_floor(10); enemy_x[i]=x; enemy_y[i]=y; enemy_dir[i]=core_rand(4)
```

### `act_player_move(a0=dx, a1=dy)` returns 1 moved / 0 blocked
```
nx = player_x+dx; ny = player_y+dy; c = maze_get(nx,ny)
if c == WALL:                       snd_play(SFX_BUMP);   return 0
if c == EXIT and has_key == 0:      snd_play(SFX_LOCKED); return 0
player_x,y = nx,ny; seen[(ny<<5)+nx] |= TRAIL_BIT
COIN : maze_set(nx,ny,FLOOR); act_add_score(PTS_COIN);  snd_play(SFX_COIN)
KEY  : maze_set(nx,ny,FLOOR); has_key = 1; act_add_score(PTS_KEY); snd_play(SFX_KEY)
CLOCK: maze_set(nx,ny,FLOOR); deadline_ms += CLOCK_BONUS_MS; act_add_score(PTS_CLOCK); snd_play(SFX_CLOCK)
EXIT : level_won = 1
FLOOR: snd_play(SFX_STEP)
return 1
```

### `act_enemies_update()`: patrol and chase AI ("Sentinels")
```
enemy_timer++; if enemy_timer < enemy_period: return; enemy_timer = 0
for i < enemy_count:
   free(d) := target (ex+dir_dx[d], ey+dir_dy[d]) is not WALL and not EXIT   (use maze_get)
   dist = |ex-player_x| + |ey-player_y|
   if dist <= CHASE_RANGE and core_rand(4) != 0:          # 75 % chase
        pick the free d whose target minimises Manhattan distance to the player
   else:                                                  # patrol
        cands = free dirs except reverse = (dir+2)&3
        if cands empty: d = reverse (dead end)
        elif dir in cands and core_rand(10) < 7: d = dir  # keep going straight
        else: d = cands[core_rand(len)]
   if a d was found: move enemy one cell, enemy_dir[i] = d
```
Keep `i`, ex, ey and the best d in `s` registers, because every `maze_get` and `core_rand` call clobbers `t` registers.

### `act_enemy_at(a0=x, a1=y)` returns index+1 or 0. **RV32I-only, no calls.**
A simple loop over `enemy_count` that compares `enemy_x[i]` and `enemy_y[i]`. Part 3 will measure and unroll it, so keep it plain and readable.

### `act_check_hit()` returns 1 if a life was lost
`if invuln_frames > 0: return 0`. If `act_enemy_at(player_x, player_y)` is non-zero: `act_lose_life()` and return 1. Otherwise return 0.

### `act_lose_life()`
`lives--; hud_dirty = 1; snd_play(SFX_HIT); ren_flash(C_FLASH_HIT); player_x,y = start_x,y; invuln_frames = INVULN_FRAMES; need_full_redraw = 1`

### `act_add_score(a0=pts)`
`score = min(score + pts, SCORE_MAX); hud_dirty = 1`

---

## B. `src/game.asm`

Private data: `game_pause_t: .word 0`, `game_last_sec: .word -1`.

### `game_main()`
```
game_load_hiscore()
TITLE:    ui_title_screen(); core_seed_rng()
NEWGAME:  score = 0; lives = START_LIVES; level = 1; new_high = 0
LEVEL:    game_load_level(); ui_level_intro()
          r = game_play_level()
          if r == RES_WON:
               tb = (time_left_ms / 1000) * PTS_PER_SEC        # divu/mul allowed here
               lb = lives * PTS_PER_LIFE
               act_add_score(tb); act_add_score(lb)
               ren_wipe(cur_theme.accent); ui_level_clear(tb, lb)
               level++; if level > NUM_LEVELS: game_check_high(); ui_victory(); goto TITLE
               goto LEVEL
          if r == RES_DEAD:    ren_wipe(C_ENEMY); game_check_high(); if ui_game_over() == 1 goto NEWGAME else goto TITLE
          if r == RES_RESTART: goto NEWGAME
          if r == RES_QUIT:    goto TITLE
```
`game_check_high` is private: if score > high_score, set high_score = score, new_high = 1 and call `game_save_hiscore`.

### `game_load_level()`
```
i = level-1
cur_cfg = level_cfg + i*28   (i*28 = (i<<5) - (i<<2));  cur_theme = theme_tbl + i*24 = (i<<4)+(i<<3)
fog_radius = cfg[LC_FOG]
maze_generate(cfg[LC_BRAID]); maze_place_items(cfg[LC_COINS], cfg[LC_CLOCKS])
act_init(); ren_reset()
time_limit_ms = cfg[LC_TIME_MS]; time_left_ms = time_limit_ms
flares_left = (fog_radius > 0) ? FLARES_PER_LVL : 0; flare_frames = 0
hud_dirty = 1; need_full_redraw = 1; game_last_sec = -1
```

### `game_play_level()`: **the hot loop** (Part 2 analyses this, so comment it well)
```
core_clear_screen(C_BLACK); deadline_ms = core_time_ms() + time_limit_ms
hud_dirty = 1; need_full_redraw = 1
LOOP:
  frame_count++
  k = core_read_key()
  'w','a','s','d' -> act_player_move(dx,dy); act_check_hit()
  'p' -> PAUSE: game_pause_t = now; ui_pause_overlay()
                wait: k2 = core_wait_key(); 'p' resumes, 'q' -> return RES_QUIT, 'm' -> snd_toggle_mute
                deadline_ms += now - game_pause_t; need_full_redraw = 1; hud_dirty = 1
  'f' -> if flares_left > 0 and fog_radius > 0: flares_left--; flare_frames = FLARE_FRAMES; need_full_redraw = 1; snd_play(SFX_FLARE)
  'm' -> snd_toggle_mute()
  'r' -> return RES_RESTART
  'q' -> return RES_QUIT
  if level_won: return RES_WON
  act_enemies_update(); act_check_hit()
  if lives == 0: return RES_DEAD
  if game_update_timer():           # time is up
        act_lose_life(); if lives == 0: return RES_DEAD
        deadline_ms = core_time_ms() + time_limit_ms
  if flare_frames > 0: flare_frames--; if it is now 0: need_full_redraw = 1
  if invuln_frames > 0: invuln_frames--
  ren_frame()
  if hud_dirty: ui_draw_hud()
  ui_draw_timer_bar()
  snd_music_tick()
  core_sleep(FRAME_MS)
  j LOOP
```
Use a `beq` chain for key dispatch. Part 2 may later turn it into a jump table.

### `game_update_timer()` returns 1 if time is up
```
left = deadline_ms - core_time_ms()                 # signed
if left <= 0: time_left_ms = 0; return 1
time_left_ms = left
if left < WARN_TIME_MS: sec = left / 1000; if sec != game_last_sec: game_last_sec = sec; snd_play(SFX_TICK)
return 0
```

### `game_load_hiscore()` / `game_save_hiscore()`
- Load: `a0 = hiscore_file, a1 = 0, a7 = 1024` (open for read). If a0 < 0, return. Otherwise read with `a0 = fd, a1 = high_score address, a2 = 4, a7 = 63`, then close with `a7 = 57`.
- Save: the same with `a1 = 1` (write), then write with `a7 = 64` and close.

Ignore every error. The game must still work if the file can't be opened.

---

## Test: `tests/test_actors.asm`
Build and run it with `./build.ps1 -Real actors -Entry tests/test_actors.asm -Out build/test_actors.asm -Run`. Maze, render and audio are stubs here. The stub `maze_get` returns 0 (FLOOR) everywhere, so test only what works on an all-floor maze. Wall and pickup behaviour gets checked by playing in Phase 6.
1. Set `muted` = 1. Put player at (5,5), `cur_cfg` = level_cfg.
2. `act_player_move(1,0)` → returns 1 and player_x = 6. Print `MOVE PASS`.
3. `act_add_score(9995)` then `act_add_score(10)` → score = 9999. Print `CLAMP PASS`.
4. `enemy_count` = 2 with enemies at (2,2) and (6,5): `act_enemy_at(6,5)` = 2 and `act_enemy_at(1,1)` = 0. Print `ENEMYAT PASS`.
5. With lives = 3, invuln_frames = 0, player (6,5) and start (1,1): `act_check_hit` = 1, lives = 2, player back to (1,1), invuln_frames = 40. Call it again (still invulnerable) → 0. Print `HIT PASS`.
6. `act_enemies_update` with enemy_timer = enemy_period - 1 must move an enemy by exactly 1 cell (stub maze is all floor). Print `AI PASS`.

## Definition of Done
- [ ] All 5 PASS lines.
- [ ] `./build.ps1 -Real actors,game -Out build/chk_game.asm -Check` prints `RARS OK`.
- [ ] `game_play_level` is commented as the hot loop, with a header that notes it is the "main game loop: input → update → draw → wait".
