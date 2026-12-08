# MAZE RUNNER: LUMEN

A RISC-V maze game for RARS 1.6. It's the CS-339 semester project.

## Build
```powershell
./build.ps1 -Check
```
This writes `build/maze_runner.asm`, a single file containing the whole game, and checks that it assembles. Open that file in RARS.

## RARS setup
1. **Tools → Bitmap Display:** unit width/height **8**, display width/height **256**, base address **0x10040000 (heap)**, then click **Connect to Program**.
2. **Tools → Keyboard and Display MMIO Simulator:** click **Connect to Program**.
3. Put the run speed slider at **max**. Assemble with F3 and run with F5.
4. Click inside the **lower** text box of the keyboard simulator and type there while you play.

## Controls
| Key | Action |
|---|---|
| W A S D | move |
| F | flare (lights the whole maze once per level) |
| P | pause |
| M | mute |
| R | restart |
| Q | back to menu |
| SPACE / ENTER | start / continue |
