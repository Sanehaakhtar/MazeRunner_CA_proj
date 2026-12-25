# =====================================================================
#  hotloop_after.asm  --  Part 2, main game loop AFTER optimization
#  Listing for study only (it does not assemble alone).
#  One normal frame, in execution order: no key pressed, no hit, HUD unchanged.
#  Covers game_play_level with core_read_key and core_sleep inlined.
#  The bodies of the other called procedures are not counted.
#  "(2nd half)" = second machine instruction of a la / li pseudo-instruction.
#
#  N = 25, load-use hazards = 0, taken branches/jumps = 7
#  CPI = 1 + 0/25 x 1 + 7/25 x 2 = 1.560      cycles = 39
# =====================================================================
    lw t1, 28(s1)                             # LOAD    
    lui t0, 0xFFFF0                           # ALU     
    lw t2, 0(t0)                              # LOAD    
    addi t1, t1, 1                            # ALU     
    sw t1, 28(s1)                             # STORE   
    andi t2, t2, 1                            # ALU     
    bnez t2, game_pl_key                      # BRANCH  not taken
    jal act_enemies_update                    # JUMP    TAKEN
    jal act_check_hit                         # JUMP    TAKEN
    bnez a0, game_pl_hit                      # BRANCH  not taken
    jal game_update_timer                     # JUMP    TAKEN
    bnez a0, game_pl_timeout                  # BRANCH  not taken
    lw t1, 20(s1)                             # LOAD    
    lw t2, 24(s1)                             # LOAD    
    bgtz t1, game_pl_flare_t                  # BRANCH  not taken
    bgtz t2, game_pl_inv_t                    # BRANCH  not taken
    lw s2, 96(s1)                             # LOAD    
    jal ren_frame                             # JUMP    TAKEN
    bnez s2, game_pl_hud                      # BRANCH  not taken
    jal ui_draw_timer_bar                     # JUMP    TAKEN
    jal snd_music_tick                        # JUMP    TAKEN
    li a0, 30                                 # ALU     
    li a7, 32                                 # ALU     
    ecall                                     # SYSTEM  
    j game_pl_loop                            # JUMP    TAKEN
