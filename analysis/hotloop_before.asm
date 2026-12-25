# =====================================================================
#  hotloop_before.asm  --  Part 2, main game loop BEFORE optimization
#  Listing for study only (it does not assemble alone).
#  One normal frame, in execution order: no key pressed, no hit, HUD unchanged.
#  Covers game_play_level plus core_read_key and core_sleep, which are inlined in the
#  optimized version.  The bodies of the other called procedures are not counted.
#  "(2nd half)" = second machine instruction of a la / li pseudo-instruction.
#
#  N = 48, load-use hazards = 7, taken branches/jumps = 17
#  CPI = 1 + 7/48 x 1 + 17/48 x 2 = 1.854      cycles = 89
# =====================================================================
    la t0, frame_count                        # ALU     
    la t0, frame_count  (2nd half)            # ALU     
    lw t1, 0(t0)                              # LOAD    LOAD-USE
    addi t1, t1, 1                            # ALU     
    sw t1, 0(t0)                              # STORE   
    jal core_read_key                         # JUMP    TAKEN
    li t0, 0xFFFF0000                         # ALU     
    li t0, 0xFFFF0000  (2nd half)             # ALU     
    lw t1, 0(t0)                              # LOAD    LOAD-USE
    andi t1, t1, 1                            # ALU     
    beqz t1, core_rk_none                     # BRANCH  TAKEN
    li a0, 0                                  # ALU     
    ret                                       # JUMP    TAKEN
    mv s0, a0                                 # ALU     
    beqz s0, game_pl_update                   # BRANCH  TAKEN
    la t0, level_won                          # ALU     
    la t0, level_won  (2nd half)              # ALU     
    lw t0, 0(t0)                              # LOAD    LOAD-USE
    bnez t0, game_pl_won                      # BRANCH  not taken
    jal act_enemies_update                    # JUMP    TAKEN
    jal act_check_hit                         # JUMP    TAKEN
    la t0, lives                              # ALU     
    la t0, lives  (2nd half)                  # ALU     
    lw t0, 0(t0)                              # LOAD    LOAD-USE
    beqz t0, game_pl_dead                     # BRANCH  not taken
    jal game_update_timer                     # JUMP    TAKEN
    beqz a0, game_pl_flare_t                  # BRANCH  TAKEN
    la t0, flare_frames                       # ALU     
    la t0, flare_frames  (2nd half)           # ALU     
    lw t1, 0(t0)                              # LOAD    LOAD-USE
    blez t1, game_pl_inv                      # BRANCH  TAKEN
    la t0, invuln_frames                      # ALU     
    la t0, invuln_frames  (2nd half)          # ALU     
    lw t1, 0(t0)                              # LOAD    LOAD-USE
    blez t1, game_pl_draw                     # BRANCH  TAKEN
    jal ren_frame                             # JUMP    TAKEN
    la t0, hud_dirty                          # ALU     
    la t0, hud_dirty  (2nd half)              # ALU     
    lw t0, 0(t0)                              # LOAD    LOAD-USE
    beqz t0, game_pl_bar                      # BRANCH  TAKEN
    jal ui_draw_timer_bar                     # JUMP    TAKEN
    jal snd_music_tick                        # JUMP    TAKEN
    li a0, 30                                 # ALU     
    jal core_sleep                            # JUMP    TAKEN
    li a7, 32                                 # ALU     
    ecall                                     # SYSTEM  
    ret                                       # JUMP    TAKEN
    j game_pl_loop                            # JUMP    TAKEN
