# =====================================================================
#  tests/test_core.asm  --  Phase 1 test for core.asm
#  Build+run: ./build.ps1 -Real none -Entry tests/test_core.asm -Out build/test_core.asm -Run
# =====================================================================
.data
tc_pass:   .asciz "PASS\n"
tc_fail:   .asciz "FAIL\n"
tc_lfsr:   .asciz "LFSR: "
tc_rand:   .asciz "RAND: "
tc_nl:     .asciz "\n"
tc_rect:   .asciz "RECT "

.text
.globl main
# ---------------------------------------------------------------
# main (test)
#   Purpose : exercise core_ procedures and print PASS/FAIL
#   Inputs  : none   Outputs : console text   Changes : everything
# ---------------------------------------------------------------
main:
    # ---- 1. LFSR sequence from 0xACE1 ----
    la   t0, rng_state
    li   t1, 0xACE1
    sw   t1, 0(t0)
    la   a0, tc_lfsr
    li   a7, 4
    ecall
    li   s0, 5
tc_lfsr_loop:
    jal  core_lfsr_next
    li   a7, 1
    ecall
    li   a0, 32
    li   a7, 11
    ecall
    addi s0, s0, -1
    bnez s0, tc_lfsr_loop
    la   a0, tc_nl
    li   a7, 4
    ecall

    # ---- 2. core_rand(10) x10, all must be 0..9 ----
    la   a0, tc_rand
    li   a7, 4
    ecall
    li   s0, 10                 # count
    li   s1, 1                  # ok flag
tc_rand_loop:
    li   a0, 10
    jal  core_rand
    mv   s2, a0
    bltz s2, tc_rand_bad
    li   t0, 10
    blt  s2, t0, tc_rand_ok
tc_rand_bad:
    li   s1, 0
tc_rand_ok:
    mv   a0, s2
    li   a7, 1
    ecall
    li   a0, 32
    li   a7, 11
    ecall
    addi s0, s0, -1
    bnez s0, tc_rand_loop
    la   a0, tc_nl
    li   a7, 4
    ecall
    mv   a0, s1
    jal  tc_report

    # ---- 3. test pattern ----
    li   a0, C_BLACK
    jal  core_clear_screen
    li   s0, 0                  # x
tc_grad_loop:
    mv   a0, s0
    li   a1, 0
    slli a2, s0, 19             # red gradient
    jal  core_draw_pixel
    addi s0, s0, 1
    li   t0, 32
    blt  s0, t0, tc_grad_loop
    li   a0, 4
    li   a1, 8
    li   a2, 24
    li   a3, 16
    li   a4, 0x2962FF
    jal  core_fill_rect

    # ---- 4. read back pixel (10,10) ----
    la   a0, tc_rect
    li   a7, 4
    ecall
    li   t0, DISPLAY
    li   t1, 1320               # ((10*32)+10)*4
    add  t0, t0, t1
    lw   t1, 0(t0)
    li   t2, 0x2962FF
    sub  t1, t1, t2
    seqz a0, t1
    jal  tc_report

    li   a7, 10
    ecall

# ---------------------------------------------------------------
# tc_report
#   Purpose : print PASS if a0 != 0 else FAIL
#   Inputs  : a0 = flag   Outputs : none   Changes : a0, a7
# ---------------------------------------------------------------
tc_report:
    beqz a0, tc_rep_fail
    la   a0, tc_pass
    j    tc_rep_print
tc_rep_fail:
    la   a0, tc_fail
tc_rep_print:
    li   a7, 4
    ecall
    ret
