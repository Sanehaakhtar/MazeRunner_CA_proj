# PHASE 2: Maze engine (parallel with 3, 4, 5)

**Model:** Sonnet · **Time:** ~45–60 min · **Depends on:** Phase 1 · **Prefix:** `maze_`

Read `CONTRACT.md`, `src/constants.asm` and `src/globals.asm` only.

## Goal
Every level is a **new, randomly generated maze**. Phase 2 builds it with a depth-first-search backtracker driven by the LFSR, then "braids" it, opening extra walls to create loops so the player can dodge enemies. It also places the start, exit, key, coins and time clocks. This is the game's headline technical feature.

## Files you own
`src/maze.asm` (replace the stub completely and keep every API label), `tests/test_maze.asm`.

## Private data (top of `src/maze.asm`)
```asm
.data
maze_stack:     .space 720          # 180 words: DFS stack of cell indices (y<<5|x)
maze_cand:      .space 16           # up to 4 candidate directions
maze_corner_x:  .word 1, 29, 1, 29
maze_corner_y:  .word 1, 1, 23, 23
.text
```

## Algorithms

### `maze_generate(a0 = braid)`
`core_rand` clobbers t and a registers, so keep loop state in `s` registers saved on the stack.
```
1. for i in 0..799: maze[i] = CELL_WALL
2. top = 0; push idx(1,1); maze[idx(1,1)] = CELL_FLOOR
3. while top > 0:
       cur = stack[top-1]; cx = cur & 31; cy = cur >> 5
       n = 0
       for d in 0..3:
           nx = cx + 2*dir_dx[d]; ny = cy + 2*dir_dy[d]
           if 1<=nx<=29 and 1<=ny<=23 and maze[idx(nx,ny)] == CELL_WALL: cand[n++] = d
       if n == 0: top--; continue
       d = cand[core_rand(n)]
       maze[idx(cx+dir_dx[d], cy+dir_dy[d])] = CELL_FLOOR      # wall between
       maze[idx(nx,ny)] = CELL_FLOOR; push idx(nx,ny)
4. braid: done = 0, tries = 0
   while done < braid and tries < 400:
       tries++; x = 1 + core_rand(29); y = 1 + core_rand(23)
       if maze[idx(x,y)] != CELL_WALL: continue
       if x even and y odd and maze[x-1,y]==FLOOR and maze[x+1,y]==FLOOR: carve, done++
       elif x odd and y even and maze[x,y-1]==FLOOR and maze[x,y+1]==FLOOR: carve, done++
```
`idx(x,y) = (y << 5) + x`. Never use `mul` here. Column 31 and the border stay walls automatically.

### `maze_place_items(a0 = coins, a1 = clocks)`
```
c = core_rand(4); sx = corner_x[c]; sy = corner_y[c]
ex = 30 - sx; ey = 24 - sy                  # opposite corner
store start_x/y = player_x/y = (sx,sy); exit_x/y = (ex,ey); maze[ex,ey] = CELL_EXIT
key: up to 300 tries: (x,y) = maze_random_floor(14); stop when |x-ex|+|y-ey| >= 8
     (if no try passes, use the last one) -> maze_set(x,y,CELL_KEY)
coins:  repeat a0 times: (x,y) = maze_random_floor(3) -> CELL_COIN
clocks: repeat a1 times: (x,y) = maze_random_floor(8) -> CELL_CLOCK
```

### `maze_random_floor(a0 = minDist)` returns a0 = x, a1 = y
Pick a random x in 1..29 and y in 1..23 with `maze[x,y] == CELL_FLOOR`, `(x,y) != (start_x,start_y)`, and `|x-start_x| + |y-start_y| >= minDist`. After 300 failed tries, drop the distance rule but keep the other two.

### `maze_get` / `maze_set` / `maze_is_wall`
- `maze_get`: if x < 0, x > 31, y < 0 or y > 24 (use `bltu` against 32 and 25, which catches negatives too), return CELL_WALL. Otherwise `lbu` the cell.
- `maze_is_wall`: the same bounds test, then return 1 if the cell is CELL_WALL, else 0. **RV32I-only, no calls.** Write it short and branch-light, because the Part 3 analysis will measure it.

## Test: `tests/test_maze.asm`
Build and run it with `./build.ps1 -Real maze -Entry tests/test_maze.asm -Out build/test_maze.asm -Run`.

For 3 different seeds (store 0x1234, 0xBEEF and 0x0F0F into `rng_state`):
1. `maze_generate(10)` then `maze_place_items(8, 1)`.
2. Print the maze as ASCII, 25 lines × 32 characters: `#` wall, `.` floor, `$` coin, `K` key, `E` exit, `T` clock, `@` start.
3. **Connectivity check:** flood-fill (use your own BFS queue in test data) from the start over every non-wall cell. Count the reachable cells and compare with the total number of non-wall cells. Print `CONNECTED PASS` or `FAIL`.
4. Check that exactly 1 `K` and 1 `E` exist and that the coin count equals 8. Print `ITEMS PASS` or `FAIL`.
5. Check `maze_is_wall(-1,5)` = 1, `maze_is_wall(31,3)` = 1 and `maze_is_wall(start)` = 0. Print `BOUNDS PASS` or `FAIL`.

## Definition of Done
- [ ] All PASS lines appear for all 3 seeds, and the 3 ASCII mazes look different and maze-like.
- [ ] `./build.ps1 -Real maze -Out build/chk_maze.asm -Check` prints `RARS OK` (your module plus stubs. Don't build with the other agents' unfinished files).
- [ ] Every procedure has the mandatory header. No label lacks the `maze_` prefix.
