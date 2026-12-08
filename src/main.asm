# =====================================================================
#  main.asm  --  program entry point
# =====================================================================
.text
.globl main
# ---------------------------------------------------------------
# main
#   Purpose : program entry; runs the whole game then exits
#   Inputs  : none
#   Outputs : none
#   Changes : everything (never returns normally)
# ---------------------------------------------------------------
main:
    jal  game_main
    li   a7, 10
    ecall
