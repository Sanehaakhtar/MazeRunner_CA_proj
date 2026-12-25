# =====================================================================
#  ui.asm  --  Phase 5A : pixel font, HUD, timer bar and all screens
#  Prefix: ui_      Calls: core_*, snd_jingle, snd_play, snd_toggle_mute
# =====================================================================
.data
# 3x5 glyphs for ASCII 32..90 (index = ch - 32). Bit 14 = top-left pixel.
    .align 1
ui_font:
    .half 0x0000, 0x2482, 0x0000, 0x0000, 0x0000, 0x0000, 0x0000, 0x0000
    .half 0x0000, 0x0000, 0x0000, 0x0000, 0x0000, 0x01C0, 0x0000, 0x0000
    .half 0x7B6F, 0x2C97, 0x73E7, 0x73CF, 0x5BC9, 0x79CF, 0x79EF, 0x7292
    .half 0x7BEF, 0x7BCF, 0x0410, 0x0000, 0x0000, 0x0000, 0x0000, 0x0000
    .half 0x0000, 0x2BED, 0x6BAE, 0x3923, 0x6B6E, 0x79A7, 0x79A4, 0x396B
    .half 0x5BED, 0x7497, 0x126A, 0x5BAD, 0x4927, 0x5FED, 0x6B6D, 0x2B6A
    .half 0x6BA4, 0x2B73, 0x6BAD, 0x388E, 0x7492, 0x5B6F, 0x5B6A, 0x5BFD
    .half 0x5AAD, 0x5A92, 0x72A7

    .align 2
ui_numbuf:   .space 4
ui_rainbow:  .word C_PLAYER, C_KEY, C_COIN, C_EXIT_OPEN
ui_tail:     .word C_PLAYER, 0x00B5C8, 0x008090, 0x005060, 0x003038, 0x001A1E, 0x000000
ui_fw_x:     .word 0, 0, 0
ui_fw_y:     .word 0, 0, 0
ui_fw_c:     .word 0, 0, 0
ui_fw_r:     .word 0, 0, 0
# ring offsets (dx,dy multipliers): axes then diagonals
ui_ring_sgn: .byte 1,0, -1,0, 0,1, 0,-1, 1,1, -1,-1, 1,-1, -1,1

ui_s_maze:   .asciz "MAZE"
ui_s_runner: .asciz "RUNNER"
ui_s_lumen:  .asciz "LUMEN"
ui_s_space:  .asciz "SPACE"
ui_s_wasd:   .asciz "WASD"
ui_s_flare:  .asciz "F:FLARE"
ui_s_pause:  .asciz "P:PAUSE"
ui_s_mute:   .asciz "M:MUTE"
ui_s_hi:     .asciz "HI"
ui_s_level:  .asciz "LEVEL"
ui_s_fog:    .asciz "FOG"
ui_s_clear:  .asciz "CLEAR!"
ui_s_time:   .asciz "TIME"
ui_s_life:   .asciz "LIFE"
ui_s_pts:    .asciz "PTS"
ui_s_game:   .asciz "GAME"
ui_s_over:   .asciz "OVER"
ui_s_retry:  .asciz "R:RETRY"
ui_s_newhi:  .asciz "NEW HI!"
ui_s_you:    .asciz "YOU"
ui_s_win:    .asciz "WIN!"
ui_s_pausep: .asciz "PAUSE"

.text
# ---------------------------------------------------------------
# ui_glyph
#   Purpose : 15-bit glyph mask for an ASCII char (lower case -> upper)
#   Inputs  : a0 = ASCII
#   Outputs : a0 = mask (0 if unsupported)
#   Changes : a0, t0
# ---------------------------------------------------------------
ui_glyph:
    li   t0, 97
    blt  a0, t0, ui_glyph_idx
    li   t0, 122
    bgt  a0, t0, ui_glyph_idx
    addi a0, a0, -32            # lower -> upper
ui_glyph_idx:
    addi a0, a0, -32
    bltz a0, ui_glyph_zero
    li   t0, 58
    bgt  a0, t0, ui_glyph_zero
    slli a0, a0, 1
    la   t0, ui_font
    add  t0, t0, a0
    lhu  a0, 0(t0)
    ret
ui_glyph_zero:
    li   a0, 0
    ret

# ---------------------------------------------------------------
# ui_draw_char
#   Purpose : draw one 3x5 glyph, transparent background
#   Inputs  : a0 = ASCII, a1 = x, a2 = y, a3 = colour
#   Outputs : none
#   Changes : ABI (a/t registers)
# ---------------------------------------------------------------
ui_draw_char:
    addi sp, sp, -32
    sw   ra, 28(sp)
    sw   s0, 24(sp)
    sw   s1, 20(sp)
    sw   s2, 16(sp)
    sw   s3, 12(sp)
    sw   s4, 8(sp)
    sw   s5, 4(sp)
    sw   s6, 0(sp)
    mv   s1, a1
    mv   s2, a2
    mv   s3, a3
    jal  ui_glyph
    mv   s0, a0                 # mask
    li   s4, 0                  # row
    li   s6, 14                 # bit index
ui_dc_row:
    li   s5, 0                  # col
ui_dc_col:
    srl  t0, s0, s6
    andi t0, t0, 1
    beqz t0, ui_dc_skip
    add  a0, s1, s5
    add  a1, s2, s4
    mv   a2, s3
    jal  core_draw_pixel
ui_dc_skip:
    addi s6, s6, -1
    addi s5, s5, 1
    li   t0, 3
    blt  s5, t0, ui_dc_col
    addi s4, s4, 1
    li   t0, 5
    blt  s4, t0, ui_dc_row
    lw   ra, 28(sp)
    lw   s0, 24(sp)
    lw   s1, 20(sp)
    lw   s2, 16(sp)
    lw   s3, 12(sp)
    lw   s4, 8(sp)
    lw   s5, 4(sp)
    lw   s6, 0(sp)
    addi sp, sp, 32
    ret

# ---------------------------------------------------------------
# ui_draw_char2x
#   Purpose : draw one glyph at 2x size (6x10)
#   Inputs  : a0 = ASCII, a1 = x, a2 = y, a3 = colour
#   Outputs : none
#   Changes : ABI (a/t registers)
# ---------------------------------------------------------------
ui_draw_char2x:
    addi sp, sp, -32
    sw   ra, 28(sp)
    sw   s0, 24(sp)
    sw   s1, 20(sp)
    sw   s2, 16(sp)
    sw   s3, 12(sp)
    sw   s4, 8(sp)
    sw   s5, 4(sp)
    sw   s6, 0(sp)
    mv   s1, a1
    mv   s2, a2
    mv   s3, a3
    jal  ui_glyph
    mv   s0, a0
    li   s4, 0
    li   s6, 14
ui_d2_row:
    li   s5, 0
ui_d2_col:
    srl  t0, s0, s6
    andi t0, t0, 1
    beqz t0, ui_d2_skip
    slli t1, s5, 1
    add  a0, s1, t1
    slli t1, s4, 1
    add  a1, s2, t1
    li   a2, 2
    li   a3, 2
    mv   a4, s3
    jal  core_fill_rect
ui_d2_skip:
    addi s6, s6, -1
    addi s5, s5, 1
    li   t0, 3
    blt  s5, t0, ui_d2_col
    addi s4, s4, 1
    li   t0, 5
    blt  s4, t0, ui_d2_row
    lw   ra, 28(sp)
    lw   s0, 24(sp)
    lw   s1, 20(sp)
    lw   s2, 16(sp)
    lw   s3, 12(sp)
    lw   s4, 8(sp)
    lw   s5, 4(sp)
    lw   s6, 0(sp)
    addi sp, sp, 32
    ret

# ---------------------------------------------------------------
# ui_draw_text
#   Purpose : draw an .asciz string, 4 px advance
#   Inputs  : a0 = string address, a1 = x, a2 = y, a3 = colour
#   Outputs : none
#   Changes : ABI (a/t registers)
# ---------------------------------------------------------------
ui_draw_text:
    addi sp, sp, -32
    sw   ra, 28(sp)
    sw   s0, 24(sp)
    sw   s1, 20(sp)
    sw   s2, 16(sp)
    sw   s3, 12(sp)
    mv   s0, a0
    mv   s1, a1
    mv   s2, a2
    mv   s3, a3
ui_dt_loop:
    lbu  a0, 0(s0)
    beqz a0, ui_dt_done
    mv   a1, s1
    mv   a2, s2
    mv   a3, s3
    jal  ui_draw_char
    addi s1, s1, 4
    addi s0, s0, 1
    j    ui_dt_loop
ui_dt_done:
    lw   ra, 28(sp)
    lw   s0, 24(sp)
    lw   s1, 20(sp)
    lw   s2, 16(sp)
    lw   s3, 12(sp)
    addi sp, sp, 32
    ret

# ---------------------------------------------------------------
# ui_draw_text2x
#   Purpose : draw an .asciz string at 2x size, 7 px advance
#   Inputs  : a0 = string address, a1 = x, a2 = y, a3 = colour
#   Outputs : none
#   Changes : ABI (a/t registers)
# ---------------------------------------------------------------
ui_draw_text2x:
    addi sp, sp, -32
    sw   ra, 28(sp)
    sw   s0, 24(sp)
    sw   s1, 20(sp)
    sw   s2, 16(sp)
    sw   s3, 12(sp)
    mv   s0, a0
    mv   s1, a1
    mv   s2, a2
    mv   s3, a3
ui_d2t_loop:
    lbu  a0, 0(s0)
    beqz a0, ui_d2t_done
    mv   a1, s1
    mv   a2, s2
    mv   a3, s3
    jal  ui_draw_char2x
    addi s1, s1, 7
    addi s0, s0, 1
    j    ui_d2t_loop
ui_d2t_done:
    lw   ra, 28(sp)
    lw   s0, 24(sp)
    lw   s1, 20(sp)
    lw   s2, 16(sp)
    lw   s3, 12(sp)
    addi sp, sp, 32
    ret

# ---------------------------------------------------------------
# ui_num_to_digits   (RV32I only: no mul/div/ecall, no calls)
#   Purpose : split 0..9999 into 4 decimal digits by repeated subtraction
#   Inputs  : a0 = value, a1 = address of 4-byte buffer
#   Outputs : buffer = thousands, hundreds, tens, units (0..9 each)
#   Note    : loops unrolled 9 times (a digit is at most 9), so there is no
#             jump back after each subtraction (Part 3)
#   Changes : a0, t0, t1
# ---------------------------------------------------------------
ui_num_to_digits:
    li   t0, 1000
    li   t1, 0
    blt  a0, t0, ui_n2d_kd
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_kd
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_kd
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_kd
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_kd
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_kd
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_kd
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_kd
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_kd
    sub  a0, a0, t0
    addi t1, t1, 1
ui_n2d_kd:
    sb   t1, 0(a1)
    li   t0, 100
    li   t1, 0
    blt  a0, t0, ui_n2d_hd
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_hd
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_hd
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_hd
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_hd
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_hd
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_hd
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_hd
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_hd
    sub  a0, a0, t0
    addi t1, t1, 1
ui_n2d_hd:
    sb   t1, 1(a1)
    li   t0, 10
    li   t1, 0
    blt  a0, t0, ui_n2d_td
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_td
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_td
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_td
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_td
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_td
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_td
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_td
    sub  a0, a0, t0
    addi t1, t1, 1
    blt  a0, t0, ui_n2d_td
    sub  a0, a0, t0
    addi t1, t1, 1
ui_n2d_td:
    sb   t1, 2(a1)
    sb   a0, 3(a1)
    ret

# ---------------------------------------------------------------
# ui_draw_number
#   Purpose : draw a 4-digit zero-padded number on a black 15x5 box
#   Inputs  : a0 = value (clamped 0..9999), a1 = x, a2 = y, a3 = colour
#   Outputs : none
#   Changes : ABI (a/t registers)
# ---------------------------------------------------------------
ui_draw_number:
    addi sp, sp, -32
    sw   ra, 28(sp)
    sw   s0, 24(sp)
    sw   s1, 20(sp)
    sw   s2, 16(sp)
    sw   s3, 12(sp)
    sw   s4, 8(sp)
    mv   s0, a0
    mv   s1, a1
    mv   s2, a2
    mv   s3, a3
    bgez s0, ui_dn_pos
    li   s0, 0
ui_dn_pos:
    li   t0, 9999
    ble  s0, t0, ui_dn_ok
    li   s0, 9999
ui_dn_ok:
    mv   a0, s1
    mv   a1, s2
    li   a2, 15
    li   a3, 5
    li   a4, C_BLACK
    jal  core_fill_rect
    mv   a0, s0
    la   a1, ui_numbuf
    jal  ui_num_to_digits
    li   s4, 0
ui_dn_loop:
    la   t0, ui_numbuf
    add  t0, t0, s4
    lbu  a0, 0(t0)
    addi a0, a0, 48
    slli t1, s4, 2
    add  a1, s1, t1
    mv   a2, s2
    mv   a3, s3
    jal  ui_draw_char
    addi s4, s4, 1
    li   t0, 4
    blt  s4, t0, ui_dn_loop
    lw   ra, 28(sp)
    lw   s0, 24(sp)
    lw   s1, 20(sp)
    lw   s2, 16(sp)
    lw   s3, 12(sp)
    lw   s4, 8(sp)
    addi sp, sp, 32
    ret

# ---------------------------------------------------------------
# ui_draw_heart
#   Purpose : 3x3 heart  X.X / XXX / .X.  with top-left at (x, 2)
#   Inputs  : a0 = x, a1 = colour
#   Outputs : none
#   Changes : ABI (a/t registers)
# ---------------------------------------------------------------
ui_draw_heart:
    addi sp, sp, -16
    sw   ra, 12(sp)
    sw   s0, 8(sp)
    sw   s1, 4(sp)
    mv   s0, a0
    mv   s1, a1
    mv   a0, s0
    li   a1, 2
    mv   a2, s1
    jal  core_draw_pixel
    addi a0, s0, 2
    li   a1, 2
    mv   a2, s1
    jal  core_draw_pixel
    mv   a0, s0
    li   a1, 3
    li   a2, 3
    li   a3, 1
    mv   a4, s1
    jal  core_fill_rect
    addi a0, s0, 1
    li   a1, 4
    mv   a2, s1
    jal  core_draw_pixel
    lw   ra, 12(sp)
    lw   s0, 8(sp)
    lw   s1, 4(sp)
    addi sp, sp, 16
    ret

# ---------------------------------------------------------------
# ui_draw_hud
#   Purpose : redraw rows 0..5 (score, hearts, level) and clear hud_dirty
#   Inputs  : globals score, lives, level, cur_theme
#   Outputs : none
#   Changes : ABI (a/t registers)
# ---------------------------------------------------------------
ui_draw_hud:
    addi sp, sp, -16
    sw   ra, 12(sp)
    sw   s0, 8(sp)
    sw   s1, 4(sp)
    li   a0, 0
    li   a1, 0
    li   a2, 32
    li   a3, 6
    li   a4, C_BLACK
    jal  core_fill_rect
    la   t0, score
    lw   a0, 0(t0)
    li   a1, 1
    li   a2, 1
    li   a3, C_HUD_TEXT
    jal  ui_draw_number
    li   s0, 0
ui_hud_heart:
    la   t0, lives
    lw   t0, 0(t0)
    li   a1, C_HEART_OFF
    bge  s0, t0, ui_hud_hcol
    li   a1, C_HEART
ui_hud_hcol:
    slli t1, s0, 2
    addi a0, t1, 17
    jal  ui_draw_heart
    addi s0, s0, 1
    li   t0, 3
    blt  s0, t0, ui_hud_heart
    la   t0, level
    lw   a0, 0(t0)
    addi a0, a0, 48
    li   a1, 29
    li   a2, 1
    la   t0, cur_theme
    lw   t0, 0(t0)
    lw   a3, TH_ACCENT(t0)
    jal  ui_draw_char
    la   t0, hud_dirty
    sw   zero, 0(t0)
    lw   ra, 12(sp)
    lw   s0, 8(sp)
    lw   s1, 4(sp)
    addi sp, sp, 16
    ret

# ---------------------------------------------------------------
# ui_draw_timer_bar
#   Purpose : row 6 bar = time_left_ms / time_limit_ms (32 px)
#   Inputs  : globals time_left_ms, time_limit_ms, frame_count
#   Outputs : none
#   Changes : ABI (a/t registers)
# ---------------------------------------------------------------
ui_draw_timer_bar:
    addi sp, sp, -16
    sw   ra, 12(sp)
    sw   s0, 8(sp)
    sw   s1, 4(sp)
    la   t0, time_left_ms
    lw   t1, 0(t0)              # t1 = time left
    la   t0, time_limit_ms
    lw   t2, 0(t0)              # t2 = limit
    li   s0, 0                  # len
    blez t2, ui_tb_len_done
    bltz t1, ui_tb_len_done
    li   t3, 32
    mul  t3, t1, t3
    divu s0, t3, t2
    li   t3, 32
    ble  s0, t3, ui_tb_len_done
    li   s0, 32
ui_tb_len_done:
    li   s1, C_BAR_OK
    slli t3, t1, 1
    bge  t3, t2, ui_tb_col_done
    li   s1, C_BAR_WARN
    slli t3, t1, 2
    bge  t3, t2, ui_tb_col_done
    li   s1, C_BAR_CRIT
ui_tb_col_done:
    li   t3, WARN_TIME_MS
    bge  t1, t3, ui_tb_draw
    la   t0, frame_count
    lw   t0, 0(t0)
    srli t0, t0, 3
    andi t0, t0, 1
    beqz t0, ui_tb_draw
    li   a0, 0                  # blink: whole row dark
    li   a1, TIMER_ROW
    li   a2, 32
    li   a3, 1
    li   a4, C_BAR_BG
    jal  core_fill_rect
    j    ui_tb_end
ui_tb_draw:
    beqz s0, ui_tb_rest
    li   a0, 0
    li   a1, TIMER_ROW
    mv   a2, s0
    li   a3, 1
    mv   a4, s1
    jal  core_fill_rect
ui_tb_rest:
    li   t0, 32
    bge  s0, t0, ui_tb_end
    mv   a0, s0
    li   a1, TIMER_ROW
    sub  a2, t0, s0
    li   a3, 1
    li   a4, C_BAR_BG
    jal  core_fill_rect
ui_tb_end:
    lw   ra, 12(sp)
    lw   s0, 8(sp)
    lw   s1, 4(sp)
    addi sp, sp, 16
    ret

# ---------------------------------------------------------------
# ui_frame_end   (tail-calls core_sleep)
#   Purpose : frame_count++ and sleep 40 ms
#   Inputs  : none      Outputs : none
#   Changes : ABI (a/t registers)
# ---------------------------------------------------------------
ui_frame_end:
    la   t0, frame_count
    lw   t1, 0(t0)
    addi t1, t1, 1
    sw   t1, 0(t0)
    li   a0, 40
    j    core_sleep

# ---------------------------------------------------------------
# ui_border_pixel   (tail-calls core_draw_pixel)
#   Purpose : plot position p (0..123) on the outer 1-pixel frame
#   Inputs  : a0 = p, a1 = colour
#   Outputs : none
#   Changes : a0, a1, a2, t0
# ---------------------------------------------------------------
ui_border_pixel:
    mv   a2, a1
    li   t0, 31
    blt  a0, t0, ui_bp_top
    li   t0, 62
    blt  a0, t0, ui_bp_right
    li   t0, 93
    blt  a0, t0, ui_bp_bottom
    li   t0, 124                # left side: x = 0, y = 124 - p
    sub  a1, t0, a0
    li   a0, 0
    j    core_draw_pixel
ui_bp_top:
    li   a1, 0
    j    core_draw_pixel
ui_bp_right:
    addi a1, a0, -31
    li   a0, 31
    j    core_draw_pixel
ui_bp_bottom:
    li   t0, 93                 # x = 93 - p, y = 31
    sub  a0, t0, a0
    li   a1, 31
    j    core_draw_pixel

# ---------------------------------------------------------------
# ui_border_runner
#   Purpose : draw the runner head at p and its 6-pixel fading tail
#   Inputs  : a0 = head position 0..123
#   Outputs : none
#   Changes : ABI (a/t registers)
# ---------------------------------------------------------------
ui_border_runner:
    addi sp, sp, -16
    sw   ra, 12(sp)
    sw   s0, 8(sp)
    sw   s1, 4(sp)
    mv   s0, a0
    li   s1, 0
ui_br_loop:
    sub  a0, s0, s1
    bgez a0, ui_br_pos
    addi a0, a0, 124
ui_br_pos:
    slli t0, s1, 2
    la   t1, ui_tail
    add  t1, t1, t0
    lw   a1, 0(t1)
    jal  ui_border_pixel
    addi s1, s1, 1
    li   t0, 7
    blt  s1, t0, ui_br_loop
    lw   ra, 12(sp)
    lw   s0, 8(sp)
    lw   s1, 4(sp)
    addi sp, sp, 16
    ret

.data
ui_menu_lvl: .word 1           # start level chosen in the menu
ui_run_pos:  .word 0           # border runner position (shared by title/menu/help)
ui_s_play:   .asciz "PLAY"
ui_s_help:   .asciz "HELP"
ui_s_sound:  .asciz "SOUND"
ui_s_muted:  .asciz "MUTED"
ui_s_exit:   .asciz "EXIT"
ui_s_bye:    .asciz "BYE!"
    .align 2
ui_menu_txt: .word ui_s_play, ui_s_level, ui_s_help, ui_s_sound, ui_s_exit
.eqv UI_MENU_N 5
.eqv UI_C_DIM  0x7A7A8C        # unselected menu row
.text

# ---------------------------------------------------------------
# ui_title_page
#   Purpose : clear the inner area and draw the static part of a title page
#   Inputs  : a0 = page (0 = logo, 1 = help)
#   Outputs : none
#   Changes : ABI (a/t registers)
# ---------------------------------------------------------------
ui_title_page:
    addi sp, sp, -16
    sw   ra, 12(sp)
    sw   s0, 8(sp)
    mv   s0, a0
    li   a0, 1
    li   a1, 1
    li   a2, 30
    li   a3, 30
    li   a4, C_BLACK
    jal  core_fill_rect
    bnez s0, ui_tp_help
    la   a0, ui_s_runner
    li   a1, 4
    li   a2, 14
    li   a3, C_WHITE
    jal  ui_draw_text
    la   a0, ui_s_lumen
    li   a1, 6
    li   a2, 20
    li   a3, C_GOLD
    jal  ui_draw_text
    j    ui_tp_end
ui_tp_help:
    la   a0, ui_s_wasd
    li   a1, 8
    li   a2, 2
    li   a3, C_PLAYER
    jal  ui_draw_text
    la   a0, ui_s_flare
    li   a1, 2
    li   a2, 8
    li   a3, C_COIN
    jal  ui_draw_text
    la   a0, ui_s_pause
    li   a1, 2
    li   a2, 14
    li   a3, C_KEY
    jal  ui_draw_text
    la   a0, ui_s_mute
    li   a1, 2
    li   a2, 20
    li   a3, C_EXIT_OPEN
    jal  ui_draw_text
    la   a0, ui_s_hi
    li   a1, 4
    li   a2, 26
    li   a3, C_GOLD
    jal  ui_draw_text
    la   t0, high_score
    lw   a0, 0(t0)
    li   a1, 13
    li   a2, 26
    li   a3, C_WHITE
    jal  ui_draw_number
ui_tp_end:
    lw   ra, 12(sp)
    lw   s0, 8(sp)
    addi sp, sp, 16
    ret

# ---------------------------------------------------------------
# ui_runner_step   (private)
#   Purpose : draw the border runner at ui_run_pos and advance it
#   Inputs  : none (ui_run_pos)
#   Outputs : none
#   Changes : ABI (a/t registers)
# ---------------------------------------------------------------
ui_runner_step:
    addi sp, sp, -16
    sw   ra, 12(sp)
    la   t0, ui_run_pos
    lw   a0, 0(t0)
    jal  ui_border_runner
    la   t0, ui_run_pos
    lw   t1, 0(t0)
    addi t1, t1, 1
    li   t2, 124
    blt  t1, t2, ui_rs_store
    li   t1, 0
ui_rs_store:
    sw   t1, 0(t0)
    lw   ra, 12(sp)
    addi sp, sp, 16
    ret

# ---------------------------------------------------------------
# ui_menu_draw   (private)
#   Purpose : draw the 5-item main menu; the selected row is gold with
#             a cyan pointer, the others grey. LEVEL shows the start
#             level digit in that level's theme colour; SOUND shows
#             MUTED when muted.
#   Inputs  : a0 = selected row (0..UI_MENU_N-1)
#   Outputs : none
#   Changes : ABI (s0-s3 saved on stack)
# ---------------------------------------------------------------
ui_menu_draw:
    addi sp, sp, -32
    sw   ra, 28(sp)
    sw   s0, 24(sp)
    sw   s1, 20(sp)
    sw   s2, 16(sp)
    sw   s3, 12(sp)
    mv   s0, a0                 # selected row
    li   a0, 1
    li   a1, 1
    li   a2, 30
    li   a3, 30
    li   a4, C_BLACK
    jal  core_fill_rect
    li   s1, 0                  # row
ui_md_row:
    slli t0, s1, 2              # y = 2 + 6*row
    slli t1, s1, 1
    add  s2, t0, t1
    addi s2, s2, 2
    li   s3, UI_C_DIM           # colour
    bne  s1, s0, ui_md_text
    li   s3, C_GOLD
ui_md_text:
    slli t0, s1, 2
    la   t1, ui_menu_txt
    add  t1, t1, t0
    lw   a0, 0(t1)
    li   t0, 3                  # SOUND row: MUTED when muted
    bne  s1, t0, ui_md_draw
    la   t0, muted
    lw   t0, 0(t0)
    beqz t0, ui_md_draw
    la   a0, ui_s_muted
ui_md_draw:
    li   a1, 4
    mv   a2, s2
    mv   a3, s3
    jal  ui_draw_text
    li   t0, 1                  # LEVEL row: digit in the level's colour
    bne  s1, t0, ui_md_ptr
    la   t0, ui_menu_lvl
    lw   t1, 0(t0)
    addi a0, t1, 48             # '0' + level
    addi t1, t1, -1
    slli t2, t1, 4              # (level-1) * 24 = *16 + *8
    slli t1, t1, 3
    add  t1, t1, t2
    la   t2, theme_tbl
    add  t2, t2, t1
    lw   a3, TH_ACCENT(t2)
    li   a1, 24
    mv   a2, s2
    jal  ui_draw_char
ui_md_ptr:
    bne  s1, s0, ui_md_next     # pointer: (1,y+1) (1,y+2) (1,y+3) (2,y+2)
    li   a0, 1
    addi a1, s2, 1
    li   a2, C_PLAYER
    jal  core_draw_pixel
    li   a0, 1
    addi a1, s2, 2
    li   a2, C_PLAYER
    jal  core_draw_pixel
    li   a0, 1
    addi a1, s2, 3
    li   a2, C_PLAYER
    jal  core_draw_pixel
    li   a0, 2
    addi a1, s2, 2
    li   a2, C_PLAYER
    jal  core_draw_pixel
ui_md_next:
    addi s1, s1, 1
    li   t0, UI_MENU_N
    blt  s1, t0, ui_md_row
    lw   ra, 28(sp)
    lw   s0, 24(sp)
    lw   s1, 20(sp)
    lw   s2, 16(sp)
    lw   s3, 12(sp)
    addi sp, sp, 32
    ret

# ---------------------------------------------------------------
# ui_help_screen   (private)
#   Purpose : controls page (help) until any key, border runner animates
#   Inputs  : none
#   Outputs : none
#   Changes : ABI (a/t registers)
# ---------------------------------------------------------------
ui_help_screen:
    addi sp, sp, -16
    sw   ra, 12(sp)
    li   a0, 1
    jal  ui_title_page
ui_hs_loop:
    jal  ui_runner_step
    jal  core_read_key
    bnez a0, ui_hs_done
    jal  ui_frame_end
    j    ui_hs_loop
ui_hs_done:
    li   a0, SFX_SELECT
    jal  snd_play
    lw   ra, 12(sp)
    addi sp, sp, 16
    ret

# ---------------------------------------------------------------
# ui_title_screen
#   Purpose : animated splash ("MAZE RUNNER LUMEN", blinking SPACE),
#             then the MAIN MENU:  PLAY / LEVEL n / HELP / SOUND / EXIT
#             W,S move   SPACE,ENTER select   A,D change level   M mute
#   Inputs  : none
#   Outputs : a0 = start level 1..NUM_LEVELS (PLAY), or 0 (EXIT)
#   Changes : ABI (s0-s2 saved on stack)
# ---------------------------------------------------------------
ui_title_screen:
    addi sp, sp, -32
    sw   ra, 28(sp)
    sw   s0, 24(sp)
    sw   s1, 20(sp)
    sw   s2, 16(sp)
    li   a0, C_BLACK
    jal  core_clear_screen
    li   a0, JNG_TITLE
    jal  snd_jingle
    jal  core_read_key          # drop keys typed during the jingle
    li   a0, 0
    jal  ui_title_page
    li   s0, 0                  # animation time
    # ================= splash =================
ui_ti_loop:
    li   s2, 0                  # animated rainbow "MAZE"
ui_ti_maze:
    srli t0, s0, 3
    add  t0, t0, s2
    andi t0, t0, 3
    slli t0, t0, 2
    la   t1, ui_rainbow
    add  t1, t1, t0
    lw   a3, 0(t1)
    la   t2, ui_s_maze
    add  t2, t2, s2
    lbu  a0, 0(t2)
    slli t3, s2, 3              # x = 2 + 7*i
    sub  a1, t3, s2
    addi a1, a1, 2
    li   a2, 2
    jal  ui_draw_char2x
    addi s2, s2, 1
    li   t0, 4
    blt  s2, t0, ui_ti_maze
    srli t0, s0, 3              # blinking "SPACE"
    andi t0, t0, 1
    beqz t0, ui_ti_spoff
    la   a0, ui_s_space
    li   a1, 6
    li   a2, 26
    li   a3, C_WHITE
    jal  ui_draw_text
    j    ui_ti_border
ui_ti_spoff:
    li   a0, 6
    li   a1, 26
    li   a2, 19
    li   a3, 5
    li   a4, C_BLACK
    jal  core_fill_rect
ui_ti_border:
    jal  ui_runner_step
    jal  core_read_key
    beqz a0, ui_ti_next
    li   t0, KEY_SPACE
    beq  a0, t0, ui_ti_menu
    li   t0, KEY_ENTER
    beq  a0, t0, ui_ti_menu
    li   t0, 13
    beq  a0, t0, ui_ti_menu
    li   t0, KEY_M
    bne  a0, t0, ui_ti_next
    jal  snd_toggle_mute
ui_ti_next:
    addi s0, s0, 1
    jal  ui_frame_end
    j    ui_ti_loop
    # ================= main menu =================
ui_ti_menu:
    li   a0, SFX_SELECT
    jal  snd_play
    li   s1, 0                  # selected row
ui_mn_redraw:
    mv   a0, s1
    jal  ui_menu_draw
ui_mn_loop:
    jal  ui_runner_step
    jal  core_read_key
    beqz a0, ui_mn_next
    li   t0, KEY_W
    beq  a0, t0, ui_mn_up
    li   t0, KEY_S
    beq  a0, t0, ui_mn_down
    li   t0, KEY_A
    beq  a0, t0, ui_mn_left
    li   t0, KEY_D
    beq  a0, t0, ui_mn_right
    li   t0, KEY_M
    beq  a0, t0, ui_mn_mute
    li   t0, KEY_SPACE
    beq  a0, t0, ui_mn_select
    li   t0, KEY_ENTER
    beq  a0, t0, ui_mn_select
    li   t0, 13
    beq  a0, t0, ui_mn_select
ui_mn_next:
    jal  ui_frame_end
    j    ui_mn_loop
ui_mn_up:
    addi s1, s1, -1
    bgez s1, ui_mn_moved
    li   s1, UI_MENU_N
    addi s1, s1, -1
    j    ui_mn_moved
ui_mn_down:
    addi s1, s1, 1
    li   t0, UI_MENU_N
    blt  s1, t0, ui_mn_moved
    li   s1, 0
ui_mn_moved:
    li   a0, SFX_STEP
    jal  snd_play
    j    ui_mn_redraw
ui_mn_left:
    li   t0, 1
    bne  s1, t0, ui_mn_next
    la   t0, ui_menu_lvl
    lw   t1, 0(t0)
    addi t1, t1, -1
    bgtz t1, ui_mn_lvl_store
    li   t1, NUM_LEVELS
    j    ui_mn_lvl_store
ui_mn_right:
    li   t0, 1
    bne  s1, t0, ui_mn_next
ui_mn_lvl_inc:
    la   t0, ui_menu_lvl
    lw   t1, 0(t0)
    addi t1, t1, 1
    li   t2, NUM_LEVELS
    ble  t1, t2, ui_mn_lvl_store
    li   t1, 1
ui_mn_lvl_store:
    sw   t1, 0(t0)
    li   a0, SFX_SELECT
    jal  snd_play
    j    ui_mn_redraw
ui_mn_mute:
    jal  snd_toggle_mute
    j    ui_mn_redraw
ui_mn_select:
    beqz s1, ui_mn_play
    li   t0, 1
    beq  s1, t0, ui_mn_lvl_inc
    li   t0, 2
    beq  s1, t0, ui_mn_help
    li   t0, 3
    beq  s1, t0, ui_mn_mute
    # ---- EXIT: goodbye card ----
    li   a0, C_BLACK
    jal  core_clear_screen
    la   a0, ui_s_bye
    li   a1, 2
    li   a2, 11
    li   a3, C_GOLD
    jal  ui_draw_text2x
    li   a0, 800
    jal  core_sleep
    li   a0, 0
    j    ui_ti_ret
ui_mn_help:
    li   a0, SFX_SELECT
    jal  snd_play
    jal  ui_help_screen
    j    ui_mn_redraw
ui_mn_play:
    li   a0, SFX_SELECT
    jal  snd_play
    la   t0, ui_menu_lvl
    lw   a0, 0(t0)
ui_ti_ret:
    lw   ra, 28(sp)
    lw   s0, 24(sp)
    lw   s1, 20(sp)
    lw   s2, 16(sp)
    addi sp, sp, 32
    ret

# ---------------------------------------------------------------
# ui_level_intro
#   Purpose : "LEVEL n" card with theme name, ~2 s, blocking
#   Inputs  : globals level, fog_radius, level_names, cur_theme
#   Outputs : none
#   Changes : ABI (a/t registers)
# ---------------------------------------------------------------
ui_level_intro:
    addi sp, sp, -32
    sw   ra, 28(sp)
    sw   s0, 24(sp)
    sw   s1, 20(sp)
    sw   s2, 16(sp)
    li   a0, C_BLACK
    jal  core_clear_screen
    la   t0, cur_theme
    lw   t0, 0(t0)
    lw   s2, TH_ACCENT(t0)      # accent colour
    la   a0, ui_s_level
    li   a1, 6
    li   a2, 6
    li   a3, C_WHITE
    jal  ui_draw_text
    la   t0, level
    lw   s0, 0(t0)
    addi a0, s0, 48
    li   a1, 13
    li   a2, 13
    mv   a3, s2
    jal  ui_draw_char2x
    la   t0, level_names        # theme name, centred at y = 26
    addi t1, s0, -1
    slli t1, t1, 2
    add  t0, t0, t1
    lw   s1, 0(t0)
    li   t2, 0                  # strlen
ui_li_len:
    add  t3, s1, t2
    lbu  t3, 0(t3)
    beqz t3, ui_li_lend
    addi t2, t2, 1
    j    ui_li_len
ui_li_lend:
    slli t2, t2, 2
    li   t3, 33
    sub  t3, t3, t2             # 32 - 4*len + 1
    srli a1, t3, 1
    mv   a0, s1
    li   a2, 26
    mv   a3, s2
    jal  ui_draw_text
    la   t0, fog_radius
    lw   t0, 0(t0)
    blez t0, ui_li_nofog
    la   a0, ui_s_fog
    li   a1, 10
    li   a2, 1
    li   a3, 0x808080
    jal  ui_draw_text
ui_li_nofog:
    li   a0, JNG_LEVEL
    jal  snd_jingle
    li   a0, 900
    jal  core_sleep
    lw   ra, 28(sp)
    lw   s0, 24(sp)
    lw   s1, 20(sp)
    lw   s2, 16(sp)
    addi sp, sp, 32
    ret

# ---------------------------------------------------------------
# ui_level_clear
#   Purpose : score tally animation, then wait for SPACE / ENTER
#   Inputs  : a0 = time bonus, a1 = life bonus  (score already includes them)
#   Outputs : none
#   Changes : ABI (a/t registers)
# ---------------------------------------------------------------
ui_level_clear:
    addi sp, sp, -32
    sw   ra, 28(sp)
    sw   s0, 24(sp)
    sw   s1, 20(sp)
    sw   s2, 16(sp)
    sw   s3, 12(sp)
    sw   s4, 8(sp)
    mv   s0, a0
    mv   s1, a1
    li   a0, C_BLACK
    jal  core_clear_screen
    la   t0, cur_theme
    lw   t0, 0(t0)
    lw   a3, TH_ACCENT(t0)
    la   a0, ui_s_clear
    li   a1, 4
    li   a2, 2
    jal  ui_draw_text
    la   a0, ui_s_time
    li   a1, 1
    li   a2, 9
    li   a3, C_WHITE
    jal  ui_draw_text
    mv   a0, s0
    li   a1, 17
    li   a2, 9
    li   a3, C_WHITE
    jal  ui_draw_number
    la   a0, ui_s_life
    li   a1, 1
    li   a2, 15
    li   a3, C_WHITE
    jal  ui_draw_text
    mv   a0, s1
    li   a1, 17
    li   a2, 15
    li   a3, C_WHITE
    jal  ui_draw_number
    la   a0, ui_s_pts
    li   a1, 1
    li   a2, 21
    li   a3, C_WHITE
    jal  ui_draw_text
    li   a0, JNG_CLEAR
    jal  snd_jingle
    la   t0, score
    lw   s3, 0(t0)              # end value
    sub  s2, s3, s0
    sub  s2, s2, s1             # start value
    bgez s2, ui_lc_start
    li   s2, 0
ui_lc_start:
    li   s4, 0                  # step counter
ui_lc_count:
    bge  s2, s3, ui_lc_final
    mv   a0, s2
    li   a1, 17
    li   a2, 21
    li   a3, C_GOLD
    jal  ui_draw_number
    li   t0, 5
    remu t0, s4, t0
    bnez t0, ui_lc_nosnd
    li   a0, SFX_TICK
    jal  snd_play
ui_lc_nosnd:
    li   a0, 15
    jal  core_sleep
    addi s2, s2, 10
    addi s4, s4, 1
    j    ui_lc_count
ui_lc_final:
    mv   a0, s3
    li   a1, 17
    li   a2, 21
    li   a3, C_GOLD
    jal  ui_draw_number
    jal  core_read_key          # drop stale key
    li   s4, 0
ui_lc_wait:
    srli t0, s4, 3
    andi t0, t0, 1
    beqz t0, ui_lc_off
    la   a0, ui_s_space
    li   a1, 6
    li   a2, 27
    li   a3, C_WHITE
    jal  ui_draw_text
    j    ui_lc_key
ui_lc_off:
    li   a0, 6
    li   a1, 27
    li   a2, 19
    li   a3, 5
    li   a4, C_BLACK
    jal  core_fill_rect
ui_lc_key:
    jal  core_read_key
    li   t0, KEY_SPACE
    beq  a0, t0, ui_lc_done
    li   t0, KEY_ENTER
    beq  a0, t0, ui_lc_done
    li   t0, 13
    beq  a0, t0, ui_lc_done
    addi s4, s4, 1
    jal  ui_frame_end
    j    ui_lc_wait
ui_lc_done:
    lw   ra, 28(sp)
    lw   s0, 24(sp)
    lw   s1, 20(sp)
    lw   s2, 16(sp)
    lw   s3, 12(sp)
    lw   s4, 8(sp)
    addi sp, sp, 32
    ret

# ---------------------------------------------------------------
# ui_game_over
#   Purpose : GAME OVER screen; row 26 cycles score / NEW HI! / R:RETRY
#   Inputs  : globals score, new_high
#   Outputs : a0 = 1 retry (R / SPACE / ENTER), 0 back to title (Q)
#   Changes : ABI (a/t registers)
# ---------------------------------------------------------------
ui_game_over:
    addi sp, sp, -32
    sw   ra, 28(sp)
    sw   s0, 24(sp)
    sw   s1, 20(sp)
    sw   s2, 16(sp)
    sw   s3, 12(sp)
    sw   s4, 8(sp)
    li   a0, C_BLACK
    jal  core_clear_screen
    la   a0, ui_s_game
    li   a1, 2
    li   a2, 2
    li   a3, C_ENEMY
    jal  ui_draw_text2x
    la   a0, ui_s_over
    li   a1, 2
    li   a2, 13
    li   a3, C_ENEMY
    jal  ui_draw_text2x
    li   a0, JNG_GAMEOVER
    jal  snd_jingle
    jal  core_read_key          # drop keys typed during the jingle
    la   t0, new_high
    lw   t0, 0(t0)
    addi s2, t0, 2              # number of row-26 phases
    li   s0, 0                  # time
    li   s1, -1                 # last phase drawn
ui_go_loop:
    li   t0, 40
    divu t1, s0, t0
    remu s4, t1, s2
    beq  s4, s1, ui_go_key
    mv   s1, s4
    li   a0, 1
    li   a1, 26
    li   a2, 30
    li   a3, 5
    li   a4, C_BLACK
    jal  core_fill_rect
    beqz s4, ui_go_score
    addi t0, s2, -1
    beq  s4, t0, ui_go_retry
    la   a0, ui_s_newhi
    li   a1, 2
    li   a2, 26
    li   a3, C_GOLD
    jal  ui_draw_text
    j    ui_go_key
ui_go_score:
    la   t0, score
    lw   a0, 0(t0)
    li   a1, 9
    li   a2, 26
    li   a3, C_WHITE
    jal  ui_draw_number
    j    ui_go_key
ui_go_retry:
    la   a0, ui_s_retry
    li   a1, 2
    li   a2, 26
    li   a3, C_WHITE
    jal  ui_draw_text
ui_go_key:
    jal  core_read_key
    beqz a0, ui_go_next
    li   t0, KEY_R
    beq  a0, t0, ui_go_yes
    li   t0, KEY_SPACE
    beq  a0, t0, ui_go_yes
    li   t0, KEY_ENTER
    beq  a0, t0, ui_go_yes
    li   t0, KEY_Q
    beq  a0, t0, ui_go_no
    li   t0, KEY_M
    bne  a0, t0, ui_go_next
    jal  snd_toggle_mute
ui_go_next:
    addi s0, s0, 1
    jal  ui_frame_end
    j    ui_go_loop
ui_go_yes:
    li   a0, 1
    j    ui_go_ret
ui_go_no:
    li   a0, 0
ui_go_ret:
    lw   ra, 28(sp)
    lw   s0, 24(sp)
    lw   s1, 20(sp)
    lw   s2, 16(sp)
    lw   s3, 12(sp)
    lw   s4, 8(sp)
    addi sp, sp, 32
    ret

# ---------------------------------------------------------------
# ui_fw_ring
#   Purpose : plot the 8 points of a firework ring (axes + diagonals)
#   Inputs  : a0 = cx, a1 = cy, a2 = radius, a3 = colour
#   Outputs : none
#   Changes : ABI (a/t registers)
# ---------------------------------------------------------------
ui_fw_ring:
    addi sp, sp, -32
    sw   ra, 28(sp)
    sw   s0, 24(sp)
    sw   s1, 20(sp)
    sw   s2, 16(sp)
    sw   s3, 12(sp)
    sw   s4, 8(sp)
    mv   s0, a0
    mv   s1, a1
    mv   s2, a2
    mv   s3, a3
    li   s4, 0
ui_fr_loop:
    la   t0, ui_ring_sgn
    slli t1, s4, 1
    add  t0, t0, t1
    lb   t2, 0(t0)
    lb   t3, 1(t0)
    mul  t2, t2, s2
    mul  t3, t3, s2
    add  a0, s0, t2
    add  a1, s1, t3
    mv   a2, s3
    jal  core_draw_pixel
    addi s4, s4, 1
    li   t0, 8
    blt  s4, t0, ui_fr_loop
    lw   ra, 28(sp)
    lw   s0, 24(sp)
    lw   s1, 20(sp)
    lw   s2, 16(sp)
    lw   s3, 12(sp)
    lw   s4, 8(sp)
    addi sp, sp, 32
    ret

# ---------------------------------------------------------------
# ui_fw_step
#   Purpose : advance firework burst b by one radius step
#            (rad < 0 = waiting; rad = currently drawn ring 0..4)
#   Inputs  : a0 = burst index 0..2
#   Outputs : none
#   Changes : ABI (a/t registers)
# ---------------------------------------------------------------
ui_fw_step:
    addi sp, sp, -16
    sw   ra, 12(sp)
    sw   s0, 8(sp)              # byte offset of burst
    sw   s1, 4(sp)              # radius
    slli s0, a0, 2
    la   t0, ui_fw_r
    add  t0, t0, s0
    lw   s1, 0(t0)
    bgez s1, ui_fs_grow
    addi s1, s1, 1
    bltz s1, ui_fs_store
    li   a0, 24                 # wake up: pick centre + colour
    jal  core_rand
    addi a0, a0, 4
    la   t0, ui_fw_x
    add  t0, t0, s0
    sw   a0, 0(t0)
    li   a0, 24
    jal  core_rand
    addi a0, a0, 4
    la   t0, ui_fw_y
    add  t0, t0, s0
    sw   a0, 0(t0)
    li   a0, 4
    jal  core_rand
    slli a0, a0, 2
    la   t0, ui_rainbow
    add  t0, t0, a0
    lw   t1, 0(t0)
    la   t0, ui_fw_c
    add  t0, t0, s0
    sw   t1, 0(t0)
    j    ui_fs_draw
ui_fs_grow:
    la   t0, ui_fw_x            # erase the old ring
    add  t0, t0, s0
    lw   a0, 0(t0)
    la   t0, ui_fw_y
    add  t0, t0, s0
    lw   a1, 0(t0)
    mv   a2, s1
    li   a3, C_BLACK
    jal  ui_fw_ring
    addi s1, s1, 1
    li   t0, 4
    ble  s1, t0, ui_fs_draw
    li   s1, -3                 # finished: rest a few steps
ui_fs_store:
    la   t0, ui_fw_r
    add  t0, t0, s0
    sw   s1, 0(t0)
    j    ui_fs_end
ui_fs_draw:
    la   t0, ui_fw_r
    add  t0, t0, s0
    sw   s1, 0(t0)
    la   t0, ui_fw_x
    add  t0, t0, s0
    lw   a0, 0(t0)
    la   t0, ui_fw_y
    add  t0, t0, s0
    lw   a1, 0(t0)
    mv   a2, s1
    la   t0, ui_fw_c
    add  t0, t0, s0
    lw   a3, 0(t0)
    jal  ui_fw_ring
ui_fs_end:
    lw   ra, 12(sp)
    lw   s0, 8(sp)
    lw   s1, 4(sp)
    addi sp, sp, 16
    ret

# ---------------------------------------------------------------
# ui_victory
#   Purpose : YOU WIN! with fireworks, blocks until any key
#   Inputs  : global score
#   Outputs : none
#   Changes : ABI (a/t registers)
# ---------------------------------------------------------------
ui_victory:
    addi sp, sp, -32
    sw   ra, 28(sp)
    sw   s0, 24(sp)
    sw   s1, 20(sp)
    li   a0, C_BLACK
    jal  core_clear_screen
    la   t0, ui_fw_r            # staggered start
    li   t1, -1
    sw   t1, 0(t0)
    li   t1, -6
    sw   t1, 4(t0)
    li   t1, -11
    sw   t1, 8(t0)
    li   a0, JNG_VICTORY
    jal  snd_jingle
    jal  core_read_key          # drop keys typed during the jingle
    li   s0, 0
ui_vi_loop:
    andi t0, s0, 1
    bnez t0, ui_vi_text         # fireworks step every 2nd frame
    li   s1, 0
ui_vi_burst:
    mv   a0, s1
    jal  ui_fw_step
    addi s1, s1, 1
    li   t0, 3
    blt  s1, t0, ui_vi_burst
ui_vi_text:
    la   a0, ui_s_you
    li   a1, 6
    li   a2, 2
    li   a3, C_GOLD
    jal  ui_draw_text2x
    la   a0, ui_s_win
    li   a1, 2
    li   a2, 13
    li   a3, C_GOLD
    jal  ui_draw_text2x
    la   t0, score
    lw   a0, 0(t0)
    li   a1, 9
    li   a2, 26
    li   a3, C_WHITE
    jal  ui_draw_number
    jal  core_read_key
    bnez a0, ui_vi_done
    addi s0, s0, 1
    jal  ui_frame_end
    j    ui_vi_loop
ui_vi_done:
    lw   ra, 28(sp)
    lw   s0, 24(sp)
    lw   s1, 20(sp)
    addi sp, sp, 32
    ret

# ---------------------------------------------------------------
# ui_pause_overlay
#   Purpose : PAUSE panel with accent border over the maze
#   Inputs  : global cur_theme
#   Outputs : none
#   Changes : ABI (a/t registers)
# ---------------------------------------------------------------
ui_pause_overlay:
    addi sp, sp, -16
    sw   ra, 12(sp)
    sw   s0, 8(sp)
    li   a0, 4
    li   a1, 14
    li   a2, 24
    li   a3, 9
    li   a4, C_PANEL
    jal  core_fill_rect
    la   t0, cur_theme
    lw   t0, 0(t0)
    lw   s0, TH_ACCENT(t0)
    li   a0, 4
    li   a1, 14
    li   a2, 24
    li   a3, 1
    mv   a4, s0
    jal  core_fill_rect
    li   a0, 4
    li   a1, 22
    li   a2, 24
    li   a3, 1
    mv   a4, s0
    jal  core_fill_rect
    li   a0, 4
    li   a1, 14
    li   a2, 1
    li   a3, 9
    mv   a4, s0
    jal  core_fill_rect
    li   a0, 27
    li   a1, 14
    li   a2, 1
    li   a3, 9
    mv   a4, s0
    jal  core_fill_rect
    la   a0, ui_s_pausep
    li   a1, 6
    li   a2, 17
    li   a3, C_WHITE
    jal  ui_draw_text
    lw   ra, 12(sp)
    lw   s0, 8(sp)
    addi sp, sp, 16
    ret
