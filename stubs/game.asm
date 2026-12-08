# =====================================================================
#  stubs/game.asm  --  STUB module (every API label, returns 0)
#  Replaced by the real src/game.asm in its phase.
# =====================================================================
.text
# ---------------------------------------------------------------
# STUB game_main   Inputs: see CONTRACT.md   Outputs: a0 = 0   Changes: a0
# ---------------------------------------------------------------
game_main:
    ret

# ---------------------------------------------------------------
# STUB game_load_level   Inputs: see CONTRACT.md   Outputs: a0 = 0   Changes: a0
# ---------------------------------------------------------------
game_load_level:
    li   a0, 0
    ret

# ---------------------------------------------------------------
# STUB game_play_level   Inputs: see CONTRACT.md   Outputs: a0 = 0   Changes: a0
# ---------------------------------------------------------------
game_play_level:
    li   a0, 4                 # RES_QUIT
    ret

# ---------------------------------------------------------------
# STUB game_update_timer   Inputs: see CONTRACT.md   Outputs: a0 = 0   Changes: a0
# ---------------------------------------------------------------
game_update_timer:
    li   a0, 0
    ret

# ---------------------------------------------------------------
# STUB game_load_hiscore   Inputs: see CONTRACT.md   Outputs: a0 = 0   Changes: a0
# ---------------------------------------------------------------
game_load_hiscore:
    li   a0, 0
    ret

# ---------------------------------------------------------------
# STUB game_save_hiscore   Inputs: see CONTRACT.md   Outputs: a0 = 0   Changes: a0
# ---------------------------------------------------------------
game_save_hiscore:
    li   a0, 0
    ret

