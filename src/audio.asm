# =====================================================================
#  audio.asm  --  Phase 5B : sound effects, jingles, background music
#  Prefix: snd_      (RARS MIDI: ecall 31 async, ecall 33 blocking)
# =====================================================================
.data
snd_step:       .word 0
snd_timer:      .word 0

# SFX table: 4 words per id (pitch, ms, instrument, volume), index = id
snd_sfx_tbl:
    .word 0,   0,   0,   0        # 0 unused
    .word 96,  20,  115, 25       # 1 STEP
    .word 40,  80,  117, 70       # 2 BUMP
    .word 84,  90,  80,  90       # 3 COIN (first note)
    .word 72,  45,  9,   110      # 4 KEY (arpeggio handled in code)
    .word 46,  150, 30,  90       # 5 LOCKED
    .word 88,  300, 14,  90       # 6 CLOCK
    .word 36,  400, 118, 127      # 7 HIT
    .word 100, 500, 98,  100      # 8 FLARE
    .word 100, 30,  115, 90       # 9 TICK
    .word 79,  60,  80,  90       # 10 SELECT
snd_coin2:      .word 91, 140, 80, 80
snd_key_notes:  .byte 72, 76, 79, 84

# Jingles: (pitch, ms) halfword pairs, ms = 0 ends the list
    .align 2
snd_jng_title:
    .half 57,150, 60,150, 64,150, 69,150, 72,150, 76,150, 81,150, 84,300, 0,0
snd_jng_level:
    .half 67,150, 71,150, 74,150, 79,300, 0,0
snd_jng_clear:
    .half 72,100, 76,100, 79,100, 84,150, 0,50, 88,100, 91,100, 96,200, 0,0
snd_jng_over:
    .half 67,350, 63,350, 60,350, 55,700, 0,0
snd_jng_win:
    .half 72,120, 72,120, 72,120, 76,200, 72,120, 76,160, 79,400, 0,60, 79,120, 84,500, 0,0
    .align 2
snd_jng_ptrs:   .word 0, snd_jng_title, snd_jng_level, snd_jng_clear, snd_jng_over, snd_jng_win
snd_jng_inst:   .word 0, 81, 11, 9, 19, 61

# Bass patterns, 16 steps per level (0 = rest)
snd_bass:
    # GLADE: calm C minor
    .byte 36,0,0,0, 43,0,0,0, 39,0,0,0, 41,0,43,0
    # FROST: sparse A minor
    .byte 33,0,0,0, 0,0,0,0, 40,0,0,0, 0,0,38,0
    # INFERNO: driving E phrygian
    .byte 40,40,0,40, 41,0,40,40, 43,40,0,40, 41,40,38,40

.text
# ---------------------------------------------------------------
# snd_play
#   Purpose : play a sound effect (non-blocking, KEY is a short arpeggio)
#   Inputs  : a0 = SFX_* id
#   Outputs : none
#   Changes : ABI (a0-a3, a7, t0-t3)
# ---------------------------------------------------------------
snd_play:
    la   t0, muted
    lw   t0, 0(t0)
    bnez t0, snd_play_ret
    li   t0, 1
    blt  a0, t0, snd_play_ret         # id < 1
    li   t0, 10
    bgt  a0, t0, snd_play_ret         # id > 10
    li   t0, SFX_KEY
    beq  a0, t0, snd_play_key
    slli t1, a0, 4                    # id * 16 bytes
    la   t2, snd_sfx_tbl
    add  t2, t2, t1
    lw   a0, 0(t2)
    lw   a1, 4(t2)
    lw   a2, 8(t2)
    lw   a3, 12(t2)
    li   a7, 31
    ecall
    li   t0, SFX_COIN
    srli t1, t1, 4
    bne  t1, t0, snd_play_ret
    # coin: second, higher note
    la   t2, snd_coin2
    lw   a0, 0(t2)
    lw   a1, 4(t2)
    lw   a2, 8(t2)
    lw   a3, 12(t2)
    li   a7, 31
    ecall
snd_play_ret:
    ret
snd_play_key:
    la   t4, snd_key_notes
    li   t5, 0
snd_play_key_loop:
    add  t6, t4, t5
    lbu  a0, 0(t6)
    li   a1, 45
    li   a2, 9
    li   a3, 110
    li   a7, 33
    ecall
    addi t5, t5, 1                    # ecall does not touch t4-t6
    li   t6, 4
    blt  t5, t6, snd_play_key_loop
    ret

# ---------------------------------------------------------------
# snd_jingle
#   Purpose : play a jingle (blocking, ecall 33, rests use core_sleep)
#   Inputs  : a0 = JNG_* id
#   Outputs : none
#   Changes : ABI
# ---------------------------------------------------------------
snd_jingle:
    la   t0, muted
    lw   t0, 0(t0)
    bnez t0, snd_jingle_exit
    li   t0, 1
    blt  a0, t0, snd_jingle_exit
    li   t0, 5
    bgt  a0, t0, snd_jingle_exit
    addi sp, sp, -16
    sw   ra, 12(sp)
    sw   s0, 8(sp)
    sw   s1, 4(sp)
    slli t1, a0, 2
    la   t2, snd_jng_ptrs
    add  t2, t2, t1
    lw   s0, 0(t2)                    # s0 = note pointer
    la   t2, snd_jng_inst
    add  t2, t2, t1
    lw   s1, 0(t2)                    # s1 = instrument
snd_jingle_loop:
    lhu  a0, 0(s0)                    # pitch
    lhu  a1, 2(s0)                    # ms
    beqz a1, snd_jingle_done
    beqz a0, snd_jingle_rest
    mv   a2, s1
    li   a3, 100
    li   a7, 33
    ecall
    j    snd_jingle_next
snd_jingle_rest:
    mv   a0, a1
    li   a7, 32
    ecall
snd_jingle_next:
    addi s0, s0, 4
    j    snd_jingle_loop
snd_jingle_done:
    lw   ra, 12(sp)
    lw   s0, 8(sp)
    lw   s1, 4(sp)
    addi sp, sp, 16
snd_jingle_exit:
    ret

# ---------------------------------------------------------------
# snd_music_tick
#   Purpose : once per frame; plays the level bassline, tempo doubles
#             when time_left < 25% of the limit
#   Inputs  : none (reads level, time_left_ms, time_limit_ms)
#   Outputs : none
#   Changes : ABI
# ---------------------------------------------------------------
snd_music_tick:
    la   t0, muted
    lw   t0, 0(t0)
    bnez t0, snd_music_ret
    la   t0, level
    lw   t0, 0(t0)
    li   t1, 1
    bge  t0, t1, snd_music_lo_ok
    li   t0, 1
snd_music_lo_ok:
    li   t1, NUM_LEVELS
    ble  t0, t1, snd_music_hi_ok
    li   t0, NUM_LEVELS
snd_music_hi_ok:
    li   t1, 9
    sub  t1, t1, t0                   # step length: 8, 7, 6 frames
    la   t2, time_left_ms
    lw   t2, 0(t2)
    slli t2, t2, 2
    la   t3, time_limit_ms
    lw   t3, 0(t3)
    bge  t2, t3, snd_music_len_ok
    srli t1, t1, 1                    # panic tempo
snd_music_len_ok:
    la   t4, snd_timer
    lw   t5, 0(t4)
    addi t5, t5, 1
    sw   t5, 0(t4)
    blt  t5, t1, snd_music_ret
    sw   zero, 0(t4)                  # new step
    la   t4, snd_step
    lw   t5, 0(t4)
    addi t6, t5, 1
    sw   t6, 0(t4)
    andi t5, t5, 15
    addi t0, t0, -1
    slli t0, t0, 4                    # level pattern offset
    add  t0, t0, t5
    la   t2, snd_bass
    add  t2, t2, t0
    lbu  a0, 0(t2)
    beqz a0, snd_music_ret            # rest
    li   t2, 30
    mul  a1, t1, t2                   # ms = step frames * 30
    li   a2, 38
    li   a3, 60
    li   a7, 31
    ecall
snd_music_ret:
    ret

# ---------------------------------------------------------------
# snd_toggle_mute
#   Purpose : flip muted; plays SFX_SELECT when un-muting
#   Inputs  : none
#   Outputs : none
#   Changes : ABI
# ---------------------------------------------------------------
snd_toggle_mute:
    addi sp, sp, -16
    sw   ra, 12(sp)
    la   t0, muted
    lw   t1, 0(t0)
    xori t1, t1, 1
    sw   t1, 0(t0)
    bnez t1, snd_toggle_done
    li   a0, SFX_SELECT
    jal  ra, snd_play
snd_toggle_done:
    lw   ra, 12(sp)
    addi sp, sp, 16
    ret
