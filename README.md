# Super Mario Engine — 16-Bit x86 Real-Mode DOS Platformer

&lt;p&gt;
  &lt;a href=&quot;https://github.com/dawood-jibran/Super-Mario-x86-ASM/actions/workflows/build.yml&quot;&gt;
    &lt;img src=&quot;https://github.com/dawood-jibran/Super-Mario-x86-ASM/actions/workflows/build.yml/badge.svg&quot; alt=&quot;Build Super Mario (NASM)&quot; /&gt;
  &lt;/a&gt;
  &lt;img src=&quot;https://img.shields.io/badge/NASM-16--bit%20x86-blueviolet?logo=assemblyscript&amp;logoColor=white&quot; alt=&quot;NASM 16-bit x86&quot; /&gt;
  &lt;img src=&quot;https://img.shields.io/badge/Platform-MS--DOS%20%2F%20DOSBox-orange&quot; alt=&quot;MS-DOS / DOSBox&quot; /&gt;
  &lt;img src=&quot;https://img.shields.io/badge/License-MIT-green.svg&quot; alt=&quot;License: MIT&quot; /&gt;
&lt;/p&gt;

A complete side-scrolling **Super Mario** platformer written from scratch in **16-bit x86 NASM Assembly** (`ORG 100h` `.COM` executable) for the **EL-2003 — Computer Organization and Assembly Language (COAL)** semester project at **FAST-NUCES (Chiniot-Faisalabad Campus)**.

Runs in real-mode MS-DOS (`80286+` / DOSBox) with **zero external libraries or C runtime** — implementing a VGA Mode 13h graphics driver, custom 20-color DAC palette, 64 KB off-screen double-buffered framebuffer, custom hardware ISRs (`INT 09h` & `INT 08h`), `8.8` fixed-point physics, enemy AI, interactive blocks, and an 8-screen finite state machine across **17 modular assembly files** (~3,983 lines).

> 📦 **Want to play right away?** Download `MARIO.COM` and the full lab report from the [**V1.0.0 Latest Release**](https://github.com/dawood-jibran/Super-Mario-x86-ASM/releases/tag/V1.0.0).

---

## Table of Contents

1. [Contributors & Work Division](#contributors--work-division)
2. [Features](#features)
3. [Repository Structure](#repository-structure)
4. [System Architecture & Frame Pipeline](#system-architecture--frame-pipeline)
5. [Controls & Gameplay](#controls--gameplay)
6. [Build & Run Instructions](#build--run-instructions)
7. [Continuous Integration](#continuous-integration)
8. [Documentation](#documentation)
9. [License](#license)

---

## Contributors & Work Division

| Contributor | Role | Modules (17 Files Total) |
| :--- | :--- | :--- |
| **Muhammad Dawood** ([@dawood-jibran](https://github.com/dawood-jibran)) | **Part 1 (11 files)** — Core engine, memory & double buffering, VGA graphics, sprite pipeline, hardware ISRs, tilemap & camera | `mario.asm`, `const.inc`, `data.inc`, `fbuf.inc`, `video.inc`, `art.inc`, `sprite.inc`, `input.inc`, `level.inc`, `map.inc`, `camera.inc` |
| **Sheeza Nasir** ([@sheezanasir20-cyber](https://www.google.com/search?q=https%3A%2F%2Fgithub.com%2Fsheezanasir20-cyber)) | **Part 2 (6 files)** — Fixed-point physics, enemy AI & AABB collisions, blocks/scoring/HUD, compositor & state machine | `player.inc`, `enemies.inc`, `blocks.inc`, `hud.inc`, `render.inc`, `states.inc` |

* **Course:** EL-2003 — Computer Organization and Assembly Language (COAL)
* **Institution:** National University of Computer and Emerging Sciences (FAST-NUCES), Chiniot-Faisalabad Campus
* **Lab Instructor:** Muhammad Talha Dar

---

## Features

* **VGA Mode 13h (`320×200`, 256-color) Graphics:** Direct video memory access (`0xA000:0000`) with a custom 20-color DAC palette and ROM `8×8` bitmap font rendering.
* **64 KB Off-Screen Double Buffering:** Dedicated 64,000-byte framebuffer prevents tearing and flickering before flipping frames to video memory.
* **ASCII-to-Palette Sprite Pipeline:** Sprites stored as readable ASCII art are converted via `XLAT` lookup tables and blitted with transparency masking.
* **Custom Hardware Interrupts:** Hooks `INT 09h` (keyboard scan-code array for simultaneous multi-key input) and `INT 08h` (reprogrammed PIT timer running at 30 Hz) with `HLT`-based frame pacing.
* **`8.8` Fixed-Point Physics:** Smooth sub-pixel player velocity, gravity, acceleration, jumping, and collision resolution without floating-point hardware.
* **Enemy AI & Interactive World:** `RectOverlap` AABB collision handling for **Goombas**, **Koopas** (with kickable shells), **Super Mushrooms**, interactive question/brick blocks, scoring, and a live HUD.
* **`60×12` Tilemap & One-Way Camera:** Side-scrolling world layout with a one-way advancing camera and an 8-screen finite state machine (title, gameplay, pause, win, game over, etc.).

---

## Repository Structure

```text
Super-Mario-x86-ASM/
├── .github/
│   └── workflows/
│       └── build.yml                       # Automated NASM build workflow
├── src/                                    # 17 modular 16-bit x86 NASM files
│   ├── mario.asm                           # Entry point, memory setup & main loop
│   ├── const.inc                           # Constants, colors & hardware ports
│   ├── data.inc                            # Game state & entity data structures
│   ├── fbuf.inc                            # 64 KB off-screen framebuffer routines
│   ├── video.inc                           # Mode 13h setup, DAC palette & 8x8 font
│   ├── art.inc                             # ASCII sprite art & XLAT lookup tables
│   ├── sprite.inc                          # Transparent sprite blitter
│   ├── input.inc                           # Custom INT 09h keyboard & INT 08h timer ISRs
│   ├── level.inc                           # 60x12 level layout & entity spawn data
│   ├── map.inc                             # Tilemap rendering & tile queries
│   ├── camera.inc                          # One-way horizontal camera scrolling
│   ├── player.inc                          # 8.8 fixed-point player physics & movement
│   ├── enemies.inc                         # Goomba, Koopa, shell & mushroom AI + AABB
│   ├── blocks.inc                          # Interactive blocks, coins & power-ups
│   ├── hud.inc                             # Score, coins, lives & timer display
│   ├── render.inc                          # Frame compositor & buffer flip
│   └── states.inc                          # 8-screen finite state machine
├── docs/
│   └── Super Mario Game - Lab Report.pdf   # Complete technical lab report
├── .gitignore
├── LICENSE                                 # MIT License
├── Makefile                                # Build & DOSBox run targets
└── README.md
```

---

## System Architecture & Frame Pipeline

1. **Initialization (`mario.asm`):** Sets up the real-mode stack, shrinks the `.COM` memory block to 64 KB, allocates the 64,000-byte off-screen framebuffer, builds pixel-art lookup tables, switches to VGA Mode 13h, and hooks `INT 09h` and `INT 08h`.
2. **Main Loop (30 FPS):**
   * `WaitForTick` — halts the CPU (`HLT`) until the next `INT 08h` PIT timer tick.
   * `UpdateMario` — processes keyboard scan-code state and `8.8` fixed-point physics.
   * `UpdateEntities` — updates Goombas, Koopas, shells, mushrooms, and `RectOverlap` AABB collisions.
   * `Render & Flip` — composites tilemap, entities, and HUD to the off-screen buffer and copies it to `0xA000:0000`.
3. **Clean Exit:** Restores the original `INT 08h` / `INT 09h` interrupt vectors, resets text mode (`INT 10h`, mode `03h`), and returns to DOS cleanly.

---

## Controls & Gameplay

| Key | Action |
| :--- | :--- |
| **← / →** (or **A / D**) | Move Left / Right |
| **↑ / Space / W** | Jump |
| **P** | Pause / Resume |
| **Enter** | Start / Confirm |
| **Esc** | Quit to DOS |

---

## Build & Run Instructions

### Prerequisites
* [NASM](https://www.google.com/search?q=https%3A%2F%2Fwww.nasm.us%2F) (Netwide Assembler)
* [DOSBox](https://www.google.com/search?q=https%3A%2F%2Fwww.dosbox.com%2F) (or DOSBox-X / real MS-DOS)
* `make` *(optional)*

### Option 1: Using `Makefile`
```bash
git clone https://github.com/dawood-jibran/Super-Mario-x86-ASM.git
cd Super-Mario-x86-ASM

make        # Assembles MARIO.COM using NASM (-f bin -O2)
make run    # Launches MARIO.COM directly in DOSBox
make clean  # Removes compiled outputs
```

### Option 2: Assemble Manually
```bash
cd src
nasm -f bin -O2 mario.asm -o ../MARIO.COM
```

### Option 3: Run Prebuilt Release in DOSBox
1. Download `MARIO.COM` from [**Releases → V1.0.0**](https://github.com/dawood-jibran/Super-Mario-x86-ASM/releases/tag/V1.0.0).
2. Mount the folder inside DOSBox and run it:
   ```text
   mount c /path/to/folder
   c:
   MARIO.COM
   ```

---

## Continuous Integration

Every push and pull request to `main` triggers [.github/workflows/build.yml](https://www.google.com/search?q=.github%2Fworkflows%2Fbuild.yml) on `ubuntu-latest`:
1. Installs `nasm`.
2. Assembles `src/mario.asm` into `MARIO.COM` with `-f bin -O2`.
3. Uploads the compiled `MARIO.COM` as a downloadable workflow artifact.

---

## Documentation

The full semester project documentation is available in [docs/Super Mario Game - Lab Report.pdf](https://www.google.com/search?q=docs%2FSuper%2520Mario%2520Game%2520-%2520Lab%2520Report.pdf) and attached to the [**V1.0.0 Release**](https://github.com/dawood-jibran/Super-Mario-x86-ASM/releases/tag/V1.0.0).

---

## License

This project is licensed under the **MIT License** — see [LICENSE](https://www.google.com/search?q=LICENSE) for details.
