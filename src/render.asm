# =====================================================================
#  render.asm -- maze / fog / actor drawing + FX   (Phase 3, prefix ren_)
# =====================================================================
.data
ren_lpx:  .word -1          # last drawn player position
ren_lpy:  .word -1
ren_lex:  .word 0,0,0,0     # last drawn enemy positions
ren_ley:  .word 0,0,0,0
ren_pt:   .word 0,0,0,0     # sparkle bursts: frames left (0 = free slot)
ren_px:   .word 0,0,0,0
ren_py:   .word 0,0,0,0
ren_pc:   .word 0,0,0,0
ren_off8: .byte 0,-1, 1,0, 0,1, -1,0,  -1,-1, 1,-1, 1,1, -1,1   # orth then diag (dx,dy)
    .align 2
ren_item_n:   .word 0       # number of entries in ren_item_idx
ren_item_idx: .space 64     # maze[] index (halfword) of each item and the exit
.eqv REN_MAX_ITEMS    32         # capacity of ren_item_idx
.eqv REN_PLIFE        7          # sparkle lifetime in frames
.eqv REN_C_ENEMY_HOT  0xFF8A80   # chasing enemy flicker
.eqv REN_C_ENEMY_CALM 0x7C4DFF   # patrolling enemy pulse
.text

# ---------------------------------------------------------------
# ren_reset
#   Purpose : clear seen[], list the item cells, forget last positions,
#             request full redraw. Call it after the items are placed.
#   Inputs  : none
#   Outputs : none
#   Changes : ABI (a/t registers)
# ---------------------------------------------------------------
ren_reset:
    la   t0, seen
    li   t1, 0
    li   t2, MAZE_CELLS
ren_reset_loop:
    add  t3, t0, t1
    sb   zero, 0(t3)
    addi t1, t1, 1
    blt  t1, t2, ren_reset_loop
    # list every coin, key, clock and exit once, so that ren_frame does
    # not have to scan all 800 cells to animate them
    la   t0, maze
    li   t1, 0                     # cell index
    la   t3, ren_item_idx
    li   t4, 0                     # items found
ren_reset_scan:
    add  t5, t0, t1
    lbu  t5, 0(t5)
    li   t6, CELL_COIN
    blt  t5, t6, ren_reset_next    # floor or wall
    li   t6, REN_MAX_ITEMS
    bge  t4, t6, ren_reset_next    # list full
    sh   t1, 0(t3)
    addi t3, t3, 2
    addi t4, t4, 1
ren_reset_next:
    addi t1, t1, 1
    blt  t1, t2, ren_reset_scan
    la   t0, ren_item_n
    sw   t4, 0(t0)
    la   t0, ren_lpx
    li   t1, -1
    sw   t1, 0(t0)
    la   t0, ren_lpy
    sw   t1, 0(t0)
    la   t0, need_full_redraw
    li   t1, 1
    sw   t1, 0(t0)
    ret

# ---------------------------------------------------------------
# ren_is_visible
#   Purpose : fog / flare rule
#   Inputs  : a0 = x, a1 = y (maze coords)
#   Outputs : a0 = 1 visible, 0 hidden
#   Changes : a0, t0-t5
# ---------------------------------------------------------------
ren_is_visible:
    la   t0, fog_radius
    lw   t0, 0(t0)                 # r
    beqz t0, ren_vis_yes
    la   t1, flare_frames
    lw   t1, 0(t1)
    bgtz t1, ren_vis_yes
    la   t1, player_x
    lw   t1, 0(t1)
    sub  t1, a0, t1                # dx
    la   t2, player_y
    lw   t2, 0(t2)
    sub  t2, a1, t2                # dy
    bgez t1, ren_vis_dxp
    neg  t3, t1
    j    ren_vis_dxd
ren_vis_dxp:
    mv   t3, t1
ren_vis_dxd:
    bgez t2, ren_vis_dyp
    neg  t4, t2
    j    ren_vis_dyd
ren_vis_dyp:
    mv   t4, t2
ren_vis_dyd:
    bgt  t3, t0, ren_vis_no
    bgt  t4, t0, ren_vis_no
    mul  t3, t1, t1
    mul  t4, t2, t2
    add  t3, t3, t4                # dx*dx+dy*dy
    mul  t5, t0, t0
    add  t5, t5, t0                # r*r+r
    bgt  t3, t5, ren_vis_no
ren_vis_yes:
    li   a0, 1
    ret
ren_vis_no:
    li   a0, 0
    ret

# ---------------------------------------------------------------
# ren_draw_cell
#   Purpose : draw one maze cell with fog, 3D shading, animation and
#             actor overlays.
#             Walls : front face (floor below) 50% dark, top rim (floor
#                     above) 25% brighter, stone speckle otherwise.
#             Floor : checker tiles, shadow under walls, lantern glow
#                     around the player.
#             Fog   : outer ring of the torch is dimmed 25% (soft edge);
#                     once the key is held the exit glows through fog.
#             Enemy : calm violet while patrolling, hot red when chasing.
#   Inputs  : a0 = x, a1 = y (maze coords)
#   Outputs : none
#   Changes : ABI (a/t registers); sets SEEN_BIT in seen[]
# ---------------------------------------------------------------
ren_draw_cell:
    addi sp, sp, -48
    sw   ra, 0(sp)
    sw   s0, 4(sp)
    sw   s1, 8(sp)
    sw   s2, 12(sp)
    sw   s3, 16(sp)
    sw   s4, 20(sp)
    sw   s5, 24(sp)
    sw   s6, 28(sp)
    sw   s7, 32(sp)
    mv   s0, a0                    # x
    mv   s1, a1                    # y
    slli s3, s1, MAZE_SHIFT
    add  s3, s3, s0                # idx
    la   t0, maze
    add  t0, t0, s3
    lbu  s6, 0(t0)                 # cell type
    la   t0, seen
    add  s4, t0, s3                # &seen[idx]
    lbu  s7, 0(s4)                 # seen flags
    la   t0, cur_theme
    lw   s5, 0(t0)                 # theme address
    mv   a0, s0
    mv   a1, s1
    jal  ren_is_visible
    beqz a0, ren_dc_hidden
    # ---- visible: no calls from here until core_draw_pixel ----
    ori  t0, s7, SEEN_BIT
    sb   t0, 0(s4)
    la   t0, player_x
    lw   t0, 0(t0)
    sub  a3, s0, t0                # a3 = |dx| to player
    bgez a3, ren_dc_ax
    neg  a3, a3
ren_dc_ax:
    la   t0, player_y
    lw   t0, 0(t0)
    sub  a4, s1, t0                # a4 = |dy| to player
    bgez a4, ren_dc_ay
    neg  a4, a4
ren_dc_ay:
    la   t0, frame_count
    lw   a5, 0(t0)                 # a5 = frame_count
    srli t2, a5, 2                 # t2 = animation phase
    li   t3, CELL_WALL
    beq  s6, t3, ren_dc_wall
    li   t3, CELL_COIN
    beq  s6, t3, ren_dc_coin
    li   t3, CELL_KEY
    beq  s6, t3, ren_dc_key
    li   t3, CELL_CLOCK
    beq  s6, t3, ren_dc_clock
    li   t3, CELL_EXIT
    beq  s6, t3, ren_dc_exit
    # ---------- floor ----------
    lw   s2, TH_FLOOR(s5)
    andi t3, s7, TRAIL_BIT
    beqz t3, ren_dc_fchk
    lw   s2, TH_TRAIL(s5)
ren_dc_fchk:
    add  t0, s0, s1                # checker tiles: odd tiles +1/16
    andi t0, t0, 1
    beqz t0, ren_dc_fsh
    not  t0, s2
    srli t0, t0, 4
    li   t1, 0x0F0F0F
    and  t0, t0, t1
    add  s2, s2, t0
ren_dc_fsh:
    beqz s1, ren_dc_fglow          # shadow cast by the wall above
    la   t1, maze
    add  t1, t1, s3
    lbu  t0, -32(t1)
    li   t1, CELL_WALL
    bne  t0, t1, ren_dc_fglow
    srli t0, s2, 1                 # 50% shadow
    li   t1, 0x7F7F7F
    and  s2, t0, t1
ren_dc_fglow:
    li   t0, 1                     # lantern glow next to the player
    bgt  a3, t0, ren_dc_env
    bgt  a4, t0, ren_dc_env
    not  t0, s2
    srli t0, t0, 3
    li   t1, 0x1F1F1F
    and  t0, t0, t1
    add  s2, s2, t0
    j    ren_dc_env
    # ---------- wall ----------
ren_dc_wall:
    lw   s2, TH_WALL(s5)
    li   t0, 24
    bge  s1, t0, ren_dc_wtop       # bottom row has no cell below
    la   t1, maze
    add  t1, t1, s3
    lbu  t0, 32(t1)                # cell below
    li   t1, CELL_WALL
    beq  t0, t1, ren_dc_wtop
    srli t0, s2, 2                 # front face: 75% brightness
    li   t1, 0x3F3F3F
    and  t0, t0, t1
    sub  s2, s2, t0
    j    ren_dc_env
ren_dc_wtop:
    beqz s1, ren_dc_wtex
    la   t1, maze
    add  t1, t1, s3
    lbu  t0, -32(t1)               # cell above
    li   t1, CELL_WALL
    beq  t0, t1, ren_dc_wtex
    not  t0, s2                    # top rim: 25% toward white
    srli t0, t0, 2
    li   t1, 0x3F3F3F
    and  t0, t0, t1
    add  s2, s2, t0
    j    ren_dc_env
ren_dc_wtex:
    slli t0, s1, 1                 # stone speckle where (x+3y)%8 == 0
    add  t0, t0, s1
    add  t0, t0, s0
    andi t0, t0, 7
    bnez t0, ren_dc_env
    srli t0, s2, 3
    li   t1, 0x1F1F1F
    and  t0, t0, t1
    sub  s2, s2, t0
    j    ren_dc_env
    # ---------- items ----------
ren_dc_coin:
    add  t3, t2, s0
    add  t3, t3, s1
    andi t3, t3, 1
    li   s2, C_COIN
    beqz t3, ren_dc_env
    li   s2, C_COIN2
    j    ren_dc_env
ren_dc_key:
    andi t3, t2, 1
    li   s2, C_KEY
    beqz t3, ren_dc_env
    li   s2, C_KEY2
    j    ren_dc_env
ren_dc_clock:
    andi t3, t2, 1
    li   s2, C_CLOCK
    beqz t3, ren_dc_env
    li   s2, C_CLOCK2
    j    ren_dc_env
ren_dc_exit:
    la   t3, has_key
    lw   t3, 0(t3)
    li   s2, C_EXIT_LOCKED
    beqz t3, ren_dc_env
    andi t3, t2, 1
    li   s2, C_EXIT_OPEN
    beqz t3, ren_dc_env
    li   s2, C_EXIT_OPEN2
    # ---------- soft torch edge ----------
ren_dc_env:
    la   t0, fog_radius
    lw   t0, 0(t0)
    blez t0, ren_dc_overlay
    la   t1, flare_frames
    lw   t1, 0(t1)
    bgtz t1, ren_dc_overlay
    mul  t1, a3, a3
    mul  t3, a4, a4
    add  t1, t1, t3                # d2
    mul  t3, t0, t0
    sub  t3, t3, t0                # r*r - r
    ble  t1, t3, ren_dc_overlay
    srli t0, s2, 2                 # outer ring: 75%
    li   t1, 0x3F3F3F
    and  t0, t0, t1
    sub  s2, s2, t0
ren_dc_overlay:
    # ---- enemy overlay ----
    la   t0, enemy_count
    lw   t4, 0(t0)
    la   t5, enemy_x
    la   t6, enemy_y
    li   t3, 0
ren_dc_eloop:
    bge  t3, t4, ren_dc_player
    lw   t0, 0(t5)
    bne  t0, s0, ren_dc_enext
    lw   t0, 0(t6)
    bne  t0, s1, ren_dc_enext
    add  t0, a3, a4                # Manhattan distance to player
    li   t1, CHASE_RANGE
    bgt  t0, t1, ren_dc_ecalm
    srli t0, a5, 1                 # chasing: fast red flicker
    andi t0, t0, 1
    li   s2, C_ENEMY
    beqz t0, ren_dc_player
    li   s2, REN_C_ENEMY_HOT
    j    ren_dc_player
ren_dc_ecalm:
    srli t0, a5, 2                 # patrolling: slow violet pulse
    andi t0, t0, 1
    li   s2, C_ENEMY2
    beqz t0, ren_dc_player
    li   s2, REN_C_ENEMY_CALM
    j    ren_dc_player
ren_dc_enext:
    addi t3, t3, 1
    addi t5, t5, 4
    addi t6, t6, 4
    j    ren_dc_eloop
ren_dc_player:
    bnez a3, ren_dc_draw           # player is at distance 0
    bnez a4, ren_dc_draw
    la   t0, invuln_frames
    lw   t0, 0(t0)
    blez t0, ren_dc_pcol
    srli t2, a5, 1
    andi t2, t2, 1
    bnez t2, ren_dc_draw           # blink off: keep colour
ren_dc_pcol:
    srli t2, a5, 3
    andi t2, t2, 1
    li   s2, C_PLAYER
    beqz t2, ren_dc_draw
    li   s2, C_PLAYER2
    j    ren_dc_draw
    # ---------- not visible ----------
ren_dc_hidden:
    li   t0, CELL_EXIT             # exit beacon: glows through fog once the key is held
    bne  s6, t0, ren_dc_hnorm
    la   t0, has_key
    lw   t0, 0(t0)
    beqz t0, ren_dc_hnorm
    la   t0, frame_count
    lw   t0, 0(t0)
    srli t0, t0, 2
    andi t0, t0, 1
    li   s2, C_EXIT_OPEN
    beqz t0, ren_dc_draw
    li   s2, C_EXIT_OPEN2
    j    ren_dc_draw
ren_dc_hnorm:
    andi t0, s7, SEEN_BIT
    li   s2, C_BLACK
    beqz t0, ren_dc_draw
    li   t0, CELL_WALL
    bne  s6, t0, ren_dc_h2
    lw   s2, TH_WALL_DIM(s5)
    li   t0, 24                    # remembered wall keeps its 3D face
    bge  s1, t0, ren_dc_draw
    la   t1, maze
    add  t1, t1, s3
    lbu  t0, 32(t1)
    li   t1, CELL_WALL
    beq  t0, t1, ren_dc_draw
    srli s2, s2, 1
    li   t0, 0x7F7F7F
    and  s2, s2, t0
    j    ren_dc_draw
ren_dc_h2:
    li   t0, CELL_EXIT
    bne  s6, t0, ren_dc_h3
    li   s2, C_EXIT_DIM
    j    ren_dc_draw
ren_dc_h3:
    lw   s2, TH_FLOOR_DIM(s5)
ren_dc_draw:
    mv   a0, s0
    addi a1, s1, MAZE_TOP
    mv   a2, s2
    jal  core_draw_pixel
    lw   ra, 0(sp)
    lw   s0, 4(sp)
    lw   s1, 8(sp)
    lw   s2, 12(sp)
    lw   s3, 16(sp)
    lw   s4, 20(sp)
    lw   s5, 24(sp)
    lw   s6, 28(sp)
    lw   s7, 32(sp)
    addi sp, sp, 48
    ret

# ---------------------------------------------------------------
# ren_full
#   Purpose : draw all 800 cells
#   Inputs  : none
#   Outputs : none
#   Changes : ABI
# ---------------------------------------------------------------
ren_full:
    addi sp, sp, -16
    sw   ra, 0(sp)
    sw   s0, 4(sp)
    li   s0, 0
ren_full_loop:
    andi a0, s0, 31
    srli a1, s0, 5
    jal  ren_draw_cell
    addi s0, s0, 1
    li   t0, MAZE_CELLS
    blt  s0, t0, ren_full_loop
    lw   ra, 0(sp)
    lw   s0, 4(sp)
    addi sp, sp, 16
    ret

# ---------------------------------------------------------------
# ren_window   (private)
#   Purpose : draw every cell with |dx|<=R and |dy|<=R, clamped to maze
#   Inputs  : a0 = cx, a1 = cy, a2 = R
#   Outputs : none
#   Changes : ABI
# ---------------------------------------------------------------
ren_window:
    addi sp, sp, -32
    sw   ra, 0(sp)
    sw   s0, 4(sp)
    sw   s1, 8(sp)
    sw   s2, 12(sp)
    sw   s3, 16(sp)
    sw   s4, 20(sp)
    sub  s2, a0, a2                # x0
    bgez s2, ren_win_x0
    li   s2, 0
ren_win_x0:
    add  s3, a0, a2                # x1
    li   t0, 31
    ble  s3, t0, ren_win_x1
    li   s3, 31
ren_win_x1:
    sub  s1, a1, a2                # y (loop var, starts at y0)
    bgez s1, ren_win_y0
    li   s1, 0
ren_win_y0:
    add  s4, a1, a2                # y1
    li   t0, 24
    ble  s4, t0, ren_win_y1
    li   s4, 24
ren_win_y1:
ren_win_row:
    bgt  s1, s4, ren_win_done
    mv   s0, s2
ren_win_col:
    bgt  s0, s3, ren_win_nexty
    mv   a0, s0
    mv   a1, s1
    jal  ren_draw_cell
    addi s0, s0, 1
    j    ren_win_col
ren_win_nexty:
    addi s1, s1, 1
    j    ren_win_row
ren_win_done:
    lw   ra, 0(sp)
    lw   s0, 4(sp)
    lw   s1, 8(sp)
    lw   s2, 12(sp)
    lw   s3, 16(sp)
    lw   s4, 20(sp)
    addi sp, sp, 32
    ret

# ---------------------------------------------------------------
# ren_save_pos   (private)
#   Purpose : remember player and enemy positions
#   Inputs  : none
#   Outputs : none
#   Changes : t0-t6
# ---------------------------------------------------------------
ren_save_pos:
    la   t0, player_x
    lw   t0, 0(t0)
    la   t1, ren_lpx
    sw   t0, 0(t1)
    la   t0, player_y
    lw   t0, 0(t0)
    la   t1, ren_lpy
    sw   t0, 0(t1)
    la   t0, enemy_count
    lw   t0, 0(t0)
    la   t1, enemy_x
    la   t2, enemy_y
    la   t3, ren_lex
    la   t4, ren_ley
ren_sp_loop:
    blez t0, ren_sp_done
    lw   t5, 0(t1)
    sw   t5, 0(t3)
    lw   t5, 0(t2)
    sw   t5, 0(t4)
    addi t0, t0, -1
    addi t1, t1, 4
    addi t2, t2, 4
    addi t3, t3, 4
    addi t4, t4, 4
    j    ren_sp_loop
ren_sp_done:
    ret

# ---------------------------------------------------------------
# ren_frame
#   Purpose : incremental per-frame redraw
#   Inputs  : none (reads globals)
#   Outputs : none
#   Changes : ABI
# ---------------------------------------------------------------
ren_frame:
    addi sp, sp, -16
    sw   ra, 0(sp)
    sw   s0, 4(sp)
    sw   s1, 8(sp)
    la   t0, need_full_redraw
    lw   t1, 0(t0)
    beqz t1, ren_fr_inc
    sw   zero, 0(t0)
    jal  ren_full
    jal  ren_save_pos
    j    ren_fr_exit
ren_fr_inc:
    li   s1, 1                     # R
    la   t0, fog_radius
    lw   t0, 0(t0)
    blez t0, ren_fr_gotR
    la   t1, flare_frames
    lw   t1, 0(t1)
    bgtz t1, ren_fr_gotR
    addi s1, t0, 1
ren_fr_gotR:
    la   t0, player_x
    lw   a0, 0(t0)
    la   t0, player_y
    lw   a1, 0(t0)
    la   t0, ren_lpx
    lw   t2, 0(t0)
    la   t0, ren_lpy
    lw   t3, 0(t0)
    bne  a0, t2, ren_fr_moved
    bne  a1, t3, ren_fr_moved
    jal  ren_draw_cell             # pulse / blink
    j    ren_fr_enemies
ren_fr_moved:
    mv   s0, a0                    # keep new x
    mv   a0, t2
    mv   a1, t3
    mv   a2, s1
    la   t0, player_y
    lw   t4, 0(t0)
    addi sp, sp, -16
    sw   t4, 0(sp)                 # save new y
    jal  ren_window                # old position
    lw   a1, 0(sp)
    addi sp, sp, 16
    mv   a0, s0
    mv   a2, s1
    jal  ren_window                # new position
ren_fr_enemies:
    li   s0, 0
ren_fr_eloop:
    la   t0, enemy_count
    lw   t0, 0(t0)
    bge  s0, t0, ren_fr_anim
    slli t1, s0, 2
    la   t2, ren_lex
    add  t2, t2, t1
    lw   a0, 0(t2)
    la   t2, ren_ley
    add  t2, t2, t1
    lw   a1, 0(t2)
    jal  ren_draw_cell             # erase old
    slli t1, s0, 2
    la   t2, enemy_x
    add  t2, t2, t1
    lw   a0, 0(t2)
    la   t2, enemy_y
    add  t2, t2, t1
    lw   a1, 0(t2)
    jal  ren_draw_cell             # draw new
    addi s0, s0, 1
    j    ren_fr_eloop
ren_fr_anim:
    la   t0, frame_count
    lw   t0, 0(t0)
    andi t0, t0, 3                  # ANIM_PERIOD-1 (ANIM_PERIOD = 4)
    bnez t0, ren_fr_save
    la   t0, ren_item_n
    lw   s1, 0(t0)                  # items left (R is not needed any more)
    la   s0, ren_item_idx           # list pointer
    blez s1, ren_fr_save
ren_fr_aloop:
    lhu  a0, 0(s0)                  # cell index
    la   t1, maze
    addi s0, s0, 2
    add  t1, t1, a0
    lbu  t1, 0(t1)
    addi s1, s1, -1
    li   t2, CELL_COIN
    blt  t1, t2, ren_fr_anext       # already picked up
    srli a1, a0, 5
    andi a0, a0, 31
    jal  ren_draw_cell
ren_fr_anext:
    bnez s1, ren_fr_aloop
ren_fr_save:
    jal  ren_save_pos
ren_fr_exit:
    jal  ren_particles             # sparkles drawn last, on top
    lw   ra, 0(sp)
    lw   s0, 4(sp)
    lw   s1, 8(sp)
    addi sp, sp, 16
    ret

# ---------------------------------------------------------------
# ren_flash
#   Purpose : fill maze area with a colour, 70 ms, then force redraw
#   Inputs  : a0 = colour
#   Outputs : none
#   Changes : ABI
# ---------------------------------------------------------------
ren_flash:
    addi sp, sp, -16
    sw   ra, 0(sp)
    mv   a4, a0
    li   a0, 0
    li   a1, MAZE_TOP
    li   a2, 32
    li   a3, 25
    jal  core_fill_rect
    li   a0, 70
    jal  core_sleep
    la   t0, need_full_redraw
    li   t1, 1
    sw   t1, 0(t0)
    lw   ra, 0(sp)
    addi sp, sp, 16
    ret

# ---------------------------------------------------------------
# ren_wipe
#   Purpose : shutter wipe over the whole screen (~200 ms)
#   Inputs  : a0 = colour
#   Outputs : none
#   Changes : ABI
# ---------------------------------------------------------------
ren_wipe:
    addi sp, sp, -16
    sw   ra, 0(sp)
    sw   s0, 4(sp)
    sw   s1, 8(sp)
    mv   s1, a0
    li   s0, 0
ren_wipe_loop:
    li   a0, 0
    mv   a1, s0
    li   a2, 32
    li   a3, 1
    mv   a4, s1
    jal  core_fill_rect
    li   a0, 0
    li   a1, 31
    sub  a1, a1, s0
    li   a2, 32
    li   a3, 1
    mv   a4, s1
    jal  core_fill_rect
    li   a0, 12
    jal  core_sleep
    addi s0, s0, 1
    li   t0, 16
    blt  s0, t0, ren_wipe_loop
    lw   ra, 0(sp)
    lw   s0, 4(sp)
    lw   s1, 8(sp)
    addi sp, sp, 16
    ret

# ---------------------------------------------------------------
# ren_burst
#   Purpose : start a sparkle burst (pickup / hit effect) at a cell.
#             Uses a free particle slot (slot 0 if all are busy).
#   Inputs  : a0 = x, a1 = y (maze coords), a2 = colour
#   Outputs : none
#   Changes : t0-t3
# ---------------------------------------------------------------
ren_burst:
    la   t0, ren_pt
    li   t1, 0                     # slot index
ren_bu_find:
    li   t2, 4
    bge  t1, t2, ren_bu_slot0
    slli t2, t1, 2
    add  t3, t0, t2
    lw   t3, 0(t3)
    beqz t3, ren_bu_use
    addi t1, t1, 1
    j    ren_bu_find
ren_bu_slot0:
    li   t1, 0
ren_bu_use:
    slli t2, t1, 2
    add  t3, t0, t2
    li   t1, REN_PLIFE
    sw   t1, 0(t3)
    la   t3, ren_px
    add  t3, t3, t2
    sw   a0, 0(t3)
    la   t3, ren_py
    add  t3, t3, t2
    sw   a1, 0(t3)
    la   t3, ren_pc
    add  t3, t3, t2
    sw   a2, 0(t3)
    ret

# ---------------------------------------------------------------
# ren_particles   (private, called at the end of ren_frame)
#   Purpose : animate sparkle bursts: erase the 8 neighbours, then
#             draw a "+" in the burst colour (young) or an "x" in
#             white (old). Slot is freed when its timer reaches 0.
#   Inputs  : none (ren_pt/px/py/pc)
#   Outputs : none
#   Changes : ABI (s0-s5 saved on stack)
# ---------------------------------------------------------------
ren_particles:
    addi sp, sp, -32
    sw   ra, 0(sp)
    sw   s0, 4(sp)
    sw   s1, 8(sp)
    sw   s2, 12(sp)
    sw   s3, 16(sp)
    sw   s4, 20(sp)
    sw   s5, 24(sp)
    li   s0, 0                     # slot
ren_pa_slot:
    li   t0, 4
    bge  s0, t0, ren_pa_done
    slli t1, s0, 2
    la   t0, ren_pt
    add  t0, t0, t1
    lw   s2, 0(t0)                 # frames left
    beqz s2, ren_pa_next
    la   t0, ren_px
    add  t0, t0, t1
    lw   s3, 0(t0)                 # burst x
    la   t0, ren_py
    add  t0, t0, t1
    lw   s4, 0(t0)                 # burst y
    la   t0, ren_pc
    add  t0, t0, t1
    lw   s5, 0(t0)                 # colour
    # ---- erase previous sparkle: redraw 8 neighbours ----
    li   s1, 0
ren_pa_erase:
    jal  ren_pa_nb                 # a0,a1 = neighbour s1, a2 = 1 if in bounds
    beqz a2, ren_pa_enext
    jal  ren_draw_cell
ren_pa_enext:
    addi s1, s1, 1
    li   t0, 8
    blt  s1, t0, ren_pa_erase
    # ---- age ----
    addi s2, s2, -1
    slli t1, s0, 2
    la   t0, ren_pt
    add  t0, t0, t1
    sw   s2, 0(t0)
    beqz s2, ren_pa_next
    # ---- draw: young = "+" in colour, old = "x" in white ----
    li   s1, 0                     # orthogonal offsets 0..3
    li   t0, 4
    bge  s2, t0, ren_pa_draw
    li   s1, 4                     # diagonal offsets 4..7
    li   s5, C_WHITE
ren_pa_draw:
    jal  ren_pa_nb
    beqz a2, ren_pa_dnext
    addi a1, a1, MAZE_TOP
    mv   a2, s5
    jal  core_draw_pixel
ren_pa_dnext:
    addi s1, s1, 1
    andi t0, s1, 3
    bnez t0, ren_pa_draw
ren_pa_next:
    addi s0, s0, 1
    j    ren_pa_slot
ren_pa_done:
    lw   ra, 0(sp)
    lw   s0, 4(sp)
    lw   s1, 8(sp)
    lw   s2, 12(sp)
    lw   s3, 16(sp)
    lw   s4, 20(sp)
    lw   s5, 24(sp)
    addi sp, sp, 32
    ret

# ---------------------------------------------------------------
# ren_pa_nb   (private leaf)
#   Purpose : neighbour k of the current burst cell
#   Inputs  : s1 = k (0..7), s3 = x, s4 = y
#   Outputs : a0 = nx, a1 = ny, a2 = 1 if inside the maze, else 0
#   Changes : a0-a2, t0, t1
# ---------------------------------------------------------------
ren_pa_nb:
    la   t0, ren_off8
    slli t1, s1, 1
    add  t0, t0, t1
    lb   t1, 0(t0)
    add  a0, s3, t1
    lb   t1, 1(t0)
    add  a1, s4, t1
    li   a2, 0
    li   t0, 32
    bgeu a0, t0, ren_pa_nb_out     # unsigned: catches negatives too
    li   t0, 25
    bgeu a1, t0, ren_pa_nb_out
    li   a2, 1
ren_pa_nb_out:
    ret

# ---------------------------------------------------------------
# ren_build_in
#   Purpose : level-start reveal: draws the maze with a diagonal
#             sweep (cells with x+y = s for s = 0..55), 8 ms per step
#   Inputs  : none
#   Outputs : none
#   Changes : ABI (s0, s1 saved on stack)
# ---------------------------------------------------------------
ren_build_in:
    addi sp, sp, -16
    sw   ra, 0(sp)
    sw   s0, 4(sp)
    sw   s1, 8(sp)
    li   s0, 0                     # s = x + y
ren_bi_diag:
    li   s1, 0                     # y
ren_bi_row:
    sub  a0, s0, s1                # x = s - y
    bltz a0, ren_bi_next
    li   t0, 31
    bgt  a0, t0, ren_bi_next
    mv   a1, s1
    jal  ren_draw_cell
ren_bi_next:
    addi s1, s1, 1
    li   t0, 25
    blt  s1, t0, ren_bi_row
    li   a0, 8
    jal  core_sleep
    addi s0, s0, 1
    li   t0, 56
    blt  s0, t0, ren_bi_diag
    jal  ren_save_pos
    lw   ra, 0(sp)
    lw   s0, 4(sp)
    lw   s1, 8(sp)
    addi sp, sp, 16
    ret
