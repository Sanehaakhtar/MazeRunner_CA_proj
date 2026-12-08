# =====================================================================
#  tests/snap_play.asm -- draws one in-game frame for a headless snapshot
#  Edit SP_LEVEL / SP_STEPS, build with build.ps1 -Entry tests/snap_play.asm,
#  then tools/snap.ps1 renders the bitmap to PNG.
# =====================================================================
.eqv SP_LEVEL  2          # level to show (1..3)
.eqv SP_STEPS  40         # random-walk player steps before the snapshot
.eqv SP_FLARE  0          # 1 = show with flare active
.data
.text
.globl main
# main (snapshot) Inputs: none Outputs: display memory Changes: everything
main:
    la   t0, muted
    li   t1, 1
    sw   t1, 0(t0)
    la   t0, rng_state
    li   t1, 0x5EED
    sw   t1, 0(t0)
    la   t0, level
    li   t1, SP_LEVEL
    sw   t1, 0(t0)
    la   t0, lives
    li   t1, 2
    sw   t1, 0(t0)
    la   t0, score
    li   t1, 1230
    sw   t1, 0(t0)
    jal  game_load_level
    li   a0, C_BLACK
    jal  core_clear_screen
    jal  ren_frame
    # random walk so the trail / fog memory show
    li   s0, SP_STEPS
sp_walk:
    beqz s0, sp_walked
    li   a0, 4
    jal  core_rand
    la   t0, dir_dx
    slli t1, a0, 2
    add  t0, t0, t1
    lw   s1, 0(t0)
    la   t0, dir_dy
    add  t0, t0, t1
    lw   s2, 0(t0)
    li   s3, 3                  # try up to 3 cells in that direction
sp_run:
    mv   a0, s1
    mv   a1, s2
    jal  act_player_move
    beqz a0, sp_next
    la   t0, frame_count
    lw   t1, 0(t0)
    addi t1, t1, 1
    sw   t1, 0(t0)
    jal  act_enemies_update
    jal  ren_frame
    addi s3, s3, -1
    bnez s3, sp_run
sp_next:
    addi s0, s0, -1
    j    sp_walk
sp_walked:
    li   t1, SP_FLARE
    beqz t1, sp_noflare
    la   t0, flare_frames
    li   t1, 20
    sw   t1, 0(t0)
    la   t0, need_full_redraw
    li   t1, 1
    sw   t1, 0(t0)
sp_noflare:
    la   t0, time_left_ms
    li   t1, 41000
    sw   t1, 0(t0)
    jal  ren_frame
    jal  ui_draw_hud
    jal  ui_draw_timer_bar
    li   a7, 10
    ecall
