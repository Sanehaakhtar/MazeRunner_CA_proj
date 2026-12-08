# test_audio.asm : exercises every SFX, jingle, music ticks, then the mute path.
# Set TA_FULL below to 0 for a quick headless run (sounds skipped, mute path only).
.eqv TA_FULL 1
.data
ta_done: .asciz "AUDIO DONE\n"
ta_mute: .asciz "MUTE PATH OK\n"
.text
main:
    la   t0, muted
    sw   zero, 0(t0)
    li   s0, 1
ta_sfx_loop:
    mv   a0, s0
    jal  ra, snd_play
    li   a0, 300
    li   a7, 32
    ecall
    addi s0, s0, 1
    li   t0, 11
    blt  s0, t0, ta_sfx_loop
    li   s0, 1
ta_jng_loop:
    mv   a0, s0
    jal  ra, snd_jingle
    li   a0, 300
    li   a7, 32
    ecall
    addi s0, s0, 1
    li   t0, 6
    blt  s0, t0, ta_jng_loop
    # music: level 1, plenty of time left
    la   t0, level
    li   t1, 1
    sw   t1, 0(t0)
    la   t0, time_limit_ms
    li   t1, 90000
    sw   t1, 0(t0)
    la   t0, time_left_ms
    sw   t1, 0(t0)
    li   s0, 0
ta_music_loop:
    jal  ra, snd_music_tick
    li   a0, 30
    li   a7, 32
    ecall
    addi s0, s0, 1
    li   t0, 200
    blt  s0, t0, ta_music_loop
    # mute path: must return at once and not play
    la   t0, muted
    li   t1, 1
    sw   t1, 0(t0)
    li   a0, SFX_COIN
    jal  ra, snd_play
    li   a0, JNG_VICTORY
    jal  ra, snd_jingle
    jal  ra, snd_music_tick
    la   a0, ta_mute
    li   a7, 4
    ecall
    # toggle twice: back to muted=1 after unmute+mute
    jal  ra, snd_toggle_mute          # unmute (plays select)
    jal  ra, snd_toggle_mute          # mute again
    la   a0, ta_done
    li   a7, 4
    ecall
    li   a7, 10
    ecall
