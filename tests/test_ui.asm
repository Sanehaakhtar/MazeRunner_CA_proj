# =====================================================================
#  tests/test_ui.asm  --  Phase 5A test for ui.asm
#  Build+run: ./build.ps1 -Real ui -Entry tests/test_ui.asm -Out build/test_ui.asm -Run
#  Set UT_DEMO to 1 for the visual demo (title, intro, clear, over, victory).
# =====================================================================
.eqv UT_DEMO 0

.data
ut_dpass:  .asciz "DIGITS PASS\n"
ut_dfail:  .asciz "DIGITS FAIL\n"
ut_hpass:  .asciz "HUD PASS\n"
ut_hfail:  .asciz "HUD FAIL\n"
ut_bpass:  .asciz "BAR PASS\n"
ut_bfail:  .asciz "BAR FAIL\n"
ut_nl:     .asciz "\n"
ut_chars:  .asciz "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ!:-"
ut_buf:    .space 8
ut_art:    .space 640              # 39 glyphs * 15 bytes (+ spare)

.text
.globl main
# ---------------------------------------------------------------
# main (test)
#   Purpose : DIGITS, glyph art, HUD and bar checks (+ optional demo)
#   Inputs  : none   Outputs : console text   Changes : everything
# ---------------------------------------------------------------
main:
    la   t0, muted
    li   t1, 1
    sw   t1, 0(t0)

    # ---- 1. ui_num_to_digits ----
    li   a0, 4071
    la   a1, ut_buf
    jal  ui_num_to_digits
    la   t0, ut_buf
    lbu  t1, 0(t0)
    li   t2, 4
    bne  t1, t2, ut_dig_fail
    lbu  t1, 1(t0)
    bnez t1, ut_dig_fail
    lbu  t1, 2(t0)
    li   t2, 7
    bne  t1, t2, ut_dig_fail
    lbu  t1, 3(t0)
    li   t2, 1
    bne  t1, t2, ut_dig_fail
    li   a0, 0
    la   a1, ut_buf
    jal  ui_num_to_digits
    la   t0, ut_buf
    lw   t1, 0(t0)
    bnez t1, ut_dig_fail
    la   a0, ut_dpass
    j    ut_dig_print
ut_dig_fail:
    la   a0, ut_dfail
ut_dig_print:
    li   a7, 4
    ecall

    # ---- 2. render every glyph through ui_draw_char and read it back ----
    li   s0, 0
ut_render:
    li   a0, 0
    li   a1, 0
    li   a2, 4
    li   a3, 6
    li   a4, C_BLACK
    jal  core_fill_rect
    la   t0, ut_chars
    add  t0, t0, s0
    lbu  a0, 0(t0)
    li   a1, 0
    li   a2, 0
    li   a3, C_WHITE
    jal  ui_draw_char
    li   s1, 0                  # row
ut_rd_row:
    li   s2, 0                  # col
ut_rd_col:
    slli t0, s1, 5
    add  t0, t0, s2
    slli t0, t0, 2
    li   t1, DISPLAY
    add  t0, t0, t1
    lw   t0, 0(t0)
    li   t1, 46                 # '.'
    beqz t0, ut_rd_store
    li   t1, 35                 # '#'
ut_rd_store:
    li   t2, 15
    mul  t3, s0, t2
    li   t2, 3
    mul  t4, s1, t2
    add  t3, t3, t4
    add  t3, t3, s2
    la   t4, ut_art
    add  t4, t4, t3
    sb   t1, 0(t4)
    addi s2, s2, 1
    li   t0, 3
    blt  s2, t0, ut_rd_col
    addi s1, s1, 1
    li   t0, 5
    blt  s1, t0, ut_rd_row
    addi s0, s0, 1
    li   t0, 39
    blt  s0, t0, ut_render

    # ---- print art: 3 groups of 13 glyphs ----
    li   s3, 0                  # group
ut_grp:
    li   t0, 13
    mul  s4, s3, t0             # first glyph index
    li   s1, 0                  # header
ut_hdr:
    add  t0, s4, s1
    la   t1, ut_chars
    add  t1, t1, t0
    lbu  a0, 0(t1)
    li   a7, 11
    ecall
    li   a0, 32
    ecall
    ecall
    ecall
    addi s1, s1, 1
    li   t0, 13
    blt  s1, t0, ut_hdr
    la   a0, ut_nl
    li   a7, 4
    ecall
    li   s1, 0                  # row
ut_prow:
    li   s2, 0                  # glyph in group
ut_pg:
    li   s5, 0                  # col
ut_pc:
    add  t0, s4, s2
    li   t1, 15
    mul  t0, t0, t1
    li   t1, 3
    mul  t1, s1, t1
    add  t0, t0, t1
    add  t0, t0, s5
    la   t1, ut_art
    add  t1, t1, t0
    lbu  a0, 0(t1)
    li   a7, 11
    ecall
    addi s5, s5, 1
    li   t0, 3
    blt  s5, t0, ut_pc
    li   a0, 32
    li   a7, 11
    ecall
    addi s2, s2, 1
    li   t0, 13
    blt  s2, t0, ut_pg
    la   a0, ut_nl
    li   a7, 4
    ecall
    addi s1, s1, 1
    li   t0, 5
    blt  s1, t0, ut_prow
    la   a0, ut_nl
    li   a7, 4
    ecall
    addi s3, s3, 1
    li   t0, 3
    blt  s3, t0, ut_grp

    # ---- 3. HUD ----
    li   a0, C_BLACK
    jal  core_clear_screen
    la   t0, score
    li   t1, 1234
    sw   t1, 0(t0)
    la   t0, lives
    li   t1, 2
    sw   t1, 0(t0)
    la   t0, level
    li   t1, 2
    sw   t1, 0(t0)
    la   t0, cur_theme
    la   t1, theme_tbl
    addi t1, t1, 24
    sw   t1, 0(t0)
    la   t0, time_left_ms
    li   t1, 30000
    sw   t1, 0(t0)
    la   t0, time_limit_ms
    li   t1, 80000
    sw   t1, 0(t0)
    la   t0, frame_count
    sw   zero, 0(t0)
    la   t0, hud_dirty
    li   t1, 1
    sw   t1, 0(t0)
    jal  ui_draw_hud
    jal  ui_draw_timer_bar
    li   a0, 17
    li   a1, 3
    jal  ut_pixel
    li   t1, C_HEART
    bne  a0, t1, ut_hud_fail
    li   a0, 21
    li   a1, 3
    jal  ut_pixel
    li   t1, C_HEART
    bne  a0, t1, ut_hud_fail
    li   a0, 25
    li   a1, 3
    jal  ut_pixel
    li   t1, C_HEART_OFF
    bne  a0, t1, ut_hud_fail
    li   a0, 29                 # level digit '2': top row is lit, accent colour
    li   a1, 1
    jal  ut_pixel
    li   t1, 0x82B1FF
    bne  a0, t1, ut_hud_fail
    li   a0, 2                  # score digit '1' (.X.) top-middle is lit, white
    li   a1, 1
    jal  ut_pixel
    li   t1, C_WHITE
    bne  a0, t1, ut_hud_fail
    la   t0, hud_dirty
    lw   t1, 0(t0)
    bnez t1, ut_hud_fail
    la   a0, ut_hpass
    j    ut_hud_print
ut_hud_fail:
    la   a0, ut_hfail
ut_hud_print:
    li   a7, 4
    ecall

    # ---- timer bar: 30000/80000*32 = 12 px, warn colour ----
    li   a0, 11
    li   a1, 6
    jal  ut_pixel
    li   t1, C_BAR_WARN
    bne  a0, t1, ut_bar_fail
    li   a0, 12
    li   a1, 6
    jal  ut_pixel
    li   t1, C_BAR_BG
    bne  a0, t1, ut_bar_fail
    la   a0, ut_bpass
    j    ut_bar_print
ut_bar_fail:
    la   a0, ut_bfail
ut_bar_print:
    li   a7, 4
    ecall

    # ---- 4. optional visual demo ----
    li   t0, UT_DEMO
    beqz t0, ut_exit
    la   t0, muted
    sw   zero, 0(t0)
    jal  ui_title_screen
    jal  ui_level_intro
    la   t0, score
    li   t1, 1500
    sw   t1, 0(t0)
    li   a0, 600
    li   a1, 200
    jal  ui_level_clear
    la   t0, new_high
    li   t1, 1
    sw   t1, 0(t0)
    jal  ui_game_over
    jal  ui_victory
ut_exit:
    li   a7, 10
    ecall

# ---------------------------------------------------------------
# ut_pixel
#   Purpose : read back the colour of screen pixel (x, y)
#   Inputs  : a0 = x, a1 = y     Outputs : a0 = colour
#   Changes : a0, t0, t1
# ---------------------------------------------------------------
ut_pixel:
    slli t0, a1, 5
    add  t0, t0, a0
    slli t0, t0, 2
    li   t1, DISPLAY
    add  t0, t0, t1
    lw   a0, 0(t0)
    ret
