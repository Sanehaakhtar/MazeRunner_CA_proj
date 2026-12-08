# =====================================================================
#  core.asm  --  low-level services: pixels, keyboard, RNG, time, sleep
#  Prefix: core_
# =====================================================================
.text

# ---------------------------------------------------------------
# core_draw_pixel
#   Purpose : write one colour unit to the bitmap display
#   Inputs  : a0 = x (0..31), a1 = y (0..31), a2 = colour 0x00RRGGBB
#   Outputs : none
#   Changes : t0, t1
# ---------------------------------------------------------------
core_draw_pixel:
    li   t0, DISPLAY
    slli t1, a1, 5              # t1 = y * 32
    add  t1, t1, a0             # t1 = y * 32 + x
    slli t1, t1, 2              # 4 bytes per pixel
    add  t0, t0, t1
    sw   a2, 0(t0)
    ret

# ---------------------------------------------------------------
# core_fill_rect
#   Purpose : fill a w x h rectangle with one colour
#   Inputs  : a0 = x, a1 = y, a2 = w, a3 = h, a4 = colour
#   Outputs : none
#   Changes : a0, a1, a2, t0, t1 (s0-s5 saved/restored on stack)
# ---------------------------------------------------------------
core_fill_rect:
    addi sp, sp, -32
    sw   ra, 0(sp)
    sw   s0, 4(sp)
    sw   s1, 8(sp)
    sw   s2, 12(sp)
    sw   s3, 16(sp)
    sw   s4, 20(sp)
    sw   s5, 24(sp)
    mv   s0, a0                 # s0 = x start
    mv   s1, a1                 # s1 = current y
    add  s2, a0, a2             # s2 = x end (exclusive)
    add  s3, a1, a3             # s3 = y end (exclusive)
    mv   s4, a4                 # s4 = colour
core_fr_row:
    bge  s1, s3, core_fr_done
    mv   s5, s0                 # s5 = current x
core_fr_col:
    bge  s5, s2, core_fr_next_row
    mv   a0, s5
    mv   a1, s1
    mv   a2, s4
    jal  core_draw_pixel
    addi s5, s5, 1
    j    core_fr_col
core_fr_next_row:
    addi s1, s1, 1
    j    core_fr_row
core_fr_done:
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
# core_clear_screen
#   Purpose : fill all 1024 display words with one colour
#   Inputs  : a0 = colour
#   Outputs : none
#   Changes : t0, t1
# ---------------------------------------------------------------
core_clear_screen:
    li   t0, DISPLAY
    li   t1, 4096               # 1024 words * 4 bytes
    add  t1, t0, t1             # t1 = end address
core_cs_loop:
    sw   a0, 0(t0)
    addi t0, t0, 4
    bltu t0, t1, core_cs_loop
    ret

# ---------------------------------------------------------------
# core_read_key
#   Purpose : non-blocking keyboard read (MMIO), upper -> lower case
#   Inputs  : none
#   Outputs : a0 = ASCII code of key, or 0 if no key is waiting
#   Changes : a0, t0, t1
# ---------------------------------------------------------------
core_read_key:
    li   t0, KEY_CTRL
    lw   t1, 0(t0)
    andi t1, t1, 1
    beqz t1, core_rk_none
    lw   a0, 4(t0)
    li   t0, 65                 # 'A'
    blt  a0, t0, core_rk_ret
    li   t0, 90                 # 'Z'
    bgt  a0, t0, core_rk_ret
    addi a0, a0, 32             # to lower case
core_rk_ret:
    ret
core_rk_none:
    li   a0, 0
    ret

# ---------------------------------------------------------------
# core_wait_key
#   Purpose : block until a key is pressed
#   Inputs  : none
#   Outputs : a0 = ASCII code (lower-cased)
#   Changes : a0, a7, t0, t1
# ---------------------------------------------------------------
core_wait_key:
    addi sp, sp, -16
    sw   ra, 0(sp)
core_wk_loop:
    jal  core_read_key
    bnez a0, core_wk_done
    li   a0, 10
    jal  core_sleep
    j    core_wk_loop
core_wk_done:
    lw   ra, 0(sp)
    addi sp, sp, 16
    ret

# ---------------------------------------------------------------
# core_lfsr_next   (RV32I-only: no mul/div/ecall/calls)
#   Purpose : advance the 16-bit Galois LFSR stored in rng_state
#   Inputs  : none (reads rng_state)
#   Outputs : a0 = next pseudo-random 16-bit value (also stored)
#   Changes : a0, t0, t1, t2
# ---------------------------------------------------------------
core_lfsr_next:
    la   t2, rng_state
    lw   a0, 0(t2)
    andi t0, a0, 1
    srli a0, a0, 1
    beqz t0, core_lfsr_done
    li   t1, 0xB400
    xor  a0, a0, t1
core_lfsr_done:
    sw   a0, 0(t2)
    ret

# ---------------------------------------------------------------
# core_rand
#   Purpose : random integer in [0, n)
#             The LFSR is stepped 8 times per call: one step only
#             shifts the state, so consecutive raw values are
#             strongly correlated; 8 steps mix in fresh bits.
#   Inputs  : a0 = n (n >= 1)
#   Outputs : a0 = random value 0..n-1
#   Changes : a0, t0, t1, t2
# ---------------------------------------------------------------
core_rand:
    addi sp, sp, -16
    sw   ra, 0(sp)
    sw   s0, 4(sp)
    sw   s1, 8(sp)
    mv   s0, a0
    li   s1, 8
core_rand_step:
    jal  core_lfsr_next
    addi s1, s1, -1
    bnez s1, core_rand_step
    remu a0, a0, s0
    lw   ra, 0(sp)
    lw   s0, 4(sp)
    lw   s1, 8(sp)
    addi sp, sp, 16
    ret

# ---------------------------------------------------------------
# core_seed_rng
#   Purpose : seed rng_state from the clock and frame_count
#   Inputs  : none
#   Outputs : none (writes rng_state, never 0)
#   Changes : a0, a1, a7, t0, t1
# ---------------------------------------------------------------
core_seed_rng:
    addi sp, sp, -16
    sw   ra, 0(sp)
    jal  core_time_ms
    la   t0, frame_count
    lw   t1, 0(t0)
    xor  a0, a0, t1
    li   t1, 0xFFFF
    and  a0, a0, t1
    bnez a0, core_sr_store
    li   a0, 0xACE1
core_sr_store:
    la   t0, rng_state
    sw   a0, 0(t0)
    lw   ra, 0(sp)
    addi sp, sp, 16
    ret

# ---------------------------------------------------------------
# core_time_ms
#   Purpose : current system time in milliseconds (low word)
#   Inputs  : none
#   Outputs : a0 = low 32 bits of time (ecall 30)
#   Changes : a0, a1, a7
# ---------------------------------------------------------------
core_time_ms:
    li   a7, 30
    ecall
    ret

# ---------------------------------------------------------------
# core_sleep
#   Purpose : pause execution
#   Inputs  : a0 = milliseconds
#   Outputs : none
#   Changes : a7
# ---------------------------------------------------------------
core_sleep:
    li   a7, 32
    ecall
    ret
