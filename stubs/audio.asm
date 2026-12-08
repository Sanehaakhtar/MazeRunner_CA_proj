# =====================================================================
#  stubs/audio.asm  --  STUB module (every API label, returns 0)
#  Replaced by the real src/audio.asm in its phase.
# =====================================================================
.text
# ---------------------------------------------------------------
# STUB snd_play   Inputs: see CONTRACT.md   Outputs: a0 = 0   Changes: a0
# ---------------------------------------------------------------
snd_play:
    li   a0, 0
    ret

# ---------------------------------------------------------------
# STUB snd_jingle   Inputs: see CONTRACT.md   Outputs: a0 = 0   Changes: a0
# ---------------------------------------------------------------
snd_jingle:
    li   a0, 0
    ret

# ---------------------------------------------------------------
# STUB snd_music_tick   Inputs: see CONTRACT.md   Outputs: a0 = 0   Changes: a0
# ---------------------------------------------------------------
snd_music_tick:
    li   a0, 0
    ret

# ---------------------------------------------------------------
# STUB snd_toggle_mute   Inputs: see CONTRACT.md   Outputs: a0 = 0   Changes: a0
# ---------------------------------------------------------------
snd_toggle_mute:
    li   a0, 0
    ret

