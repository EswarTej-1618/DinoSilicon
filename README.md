<div align="center">

# 🦕 DinoSilicon — Chrome Dino Game on FPGA

### *From pixels on a browser to gates on silicon — the T-Rex Runner, reimagined in pure hardware*

[![Verilog](https://img.shields.io/badge/Language-Verilog-blue?style=for-the-badge&logo=v&logoColor=white)](https://en.wikipedia.org/wiki/Verilog)
[![FPGA](https://img.shields.io/badge/Board-DE10--Lite-00285A?style=for-the-badge&logo=intel&logoColor=white)](https://www.terasic.com.tw/cgi-bin/page/archive.pl?No=1021)
[![Quartus](https://img.shields.io/badge/Tool-Quartus%20Prime-0071C5?style=for-the-badge&logo=intel&logoColor=white)](https://www.intel.com/content/www/us/en/products/details/fpga/development-tools/quartus-prime.html)
[![License](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)](LICENSE)

<br>

> *No internet? No problem. We took the Chrome Dino offline — all the way to hardware.*

<br>

<img src="img.jpeg" alt="Dino Game running on VGA monitor" width="700">

*The T-Rex Runner game rendered on a VGA monitor, driven entirely by FPGA hardware logic*

</div>

---

## 📖 About The Project

This project is a **pure hardware implementation** of Google Chrome's famous offline dinosaur game, built entirely in **Verilog HDL** and deployed on the **Intel DE10-Lite (MAX 10)** FPGA development board. The game renders in real-time on a **VGA monitor at 1024×768 resolution** using custom pixel-level sprite rendering — no CPU, no software, no operating system — just raw digital logic.

The dinosaur jumps over cacti with physics-based parabolic arcs, obstacles spawn with pseudo-random spacing and progressively increasing speed, and a buzzer sounds on game over. Every single pixel is computed on-the-fly by the FPGA fabric.

### ✨ Key Features

| Feature | Description |
|---------|-------------|
| 🎮 **Real-time VGA Output** | 1024×768 display with custom VGA sync signal generation |
| 🦖 **Pixel-Art Sprites** | Hand-crafted dinosaur sprites with walking animation frames |
| 🌵 **Dynamic Obstacles** | Cactus obstacles scroll across the screen with collision detection |
| 🎯 **Parabolic Jump Physics** | Smooth jump arcs computed using `y = L² - (t - L)²` formula |
| ⚡ **Progressive Difficulty** | Game speed increases over time for escalating challenge |
| 🔊 **Audio Feedback** | Buzzer output triggers on game over via GPIO |
| 🎲 **Pseudo-Random Generation** | LFSR-based random number generator for obstacle placement |
| 🔄 **Hardware Reset** | Dedicated switch for instant game restart |
| 💡 **Game Over LED** | Visual indicator on the board when the game ends |

---

## 🎬 Demo

<div align="center">

https://github.com/EswarTej-1618/DinoSilicon/blob/main/Demo.mp4

*▶️ Watch the full gameplay demo above — the dinosaur jumping over cacti in real-time, all driven by FPGA logic!*

> **Note:** If the video doesn't play inline, you can find it as `Demo.mp4` in the repository root.

</div>

---

## 🖥️ Hardware Setup

<div align="center">

<img src="DE10Lite.jpeg" alt="DE10-Lite FPGA Board" width="500">

*The Intel DE10-Lite FPGA board powering the Dino Game*

</div>

### Required Hardware

| Component | Specification |
|-----------|---------------|
| **FPGA Board** | Intel/Altera DE10-Lite (10M50DAF484C7G — MAX 10 family) |
| **Display** | Any VGA-compatible monitor (1024×768 @ 60Hz) |
| **Input** | Push button on the board (active-low, PIN_A7) |
| **Reset** | DIP switch (PIN_C10) |
| **Audio** | Buzzer/Speaker connected to GPIO (PIN_A8) |
| **Cable** | VGA cable (directly from DE10-Lite VGA port) |

### Pin Assignments

```
┌─────────────────────────────────────────────────┐
│                  PIN MAPPING                     │
├──────────────┬──────────┬───────────────────────┤
│ Signal       │ Pin      │ I/O Standard          │
├──────────────┼──────────┼───────────────────────┤
│ clk          │ PIN_P11  │ 3.3-V LVTTL           │
│ btn_jump     │ PIN_A7   │ 3.3V Schmitt Trigger  │
│ sw_reset     │ PIN_C10  │ 3.3-V LVTTL           │
│ bell         │ PIN_A8   │ 3.3-V LVTTL           │
│ led_gameover │ PIN_A9   │ 3.3-V LVTTL           │
│ red[3:0]     │ Y1,Y2,V1,AA1  │ 3.3-V LVTTL    │
│ green[3:0]   │ R1,R2,T2,W1   │ 3.3-V LVTTL    │
│ blue[3:0]    │ N2,P4,T1,P1   │ 3.3-V LVTTL    │
│ h_sync       │ PIN_N3   │ 3.3-V LVTTL           │
│ v_sync       │ PIN_N1   │ 3.3-V LVTTL           │
└──────────────┴──────────┴───────────────────────┘
```

<div align="center">

<img src="pin.jpeg" alt="Quartus Pin Planner — FPGA Pin Assignments" width="750">

*Quartus Prime Pin Planner — physical pin mapping on the MAX 10 (10M50DAF484C7G) package*

</div>

---

## 🏗️ System Architecture

The design follows a **modular architecture** with each Verilog module handling a specific responsibility. The top-level entity (`vga.bdf`) is a Block Diagram File (schematic) that wires all modules together.

### Block Diagram (Quartus BDF Schematic)

<div align="center">

<img src="block.jpeg" alt="Top-level Block Diagram in Quartus Prime" width="800">

*Top-level schematic (`vga.bdf`) in Quartus Prime — all Verilog modules wired together with I/O pins*

</div>

<br>

### Logical Architecture

```mermaid
graph TD
    CLK[🕐 50 MHz Clock] --> PLL["PLL<br/>Clock Divider"]
    PLL --> SYNC["sync.v<br/>VGA Timing"]
    PLL --> CACTUS["cactus_generator.v<br/>Obstacle Engine"]
    PLL --> GAME["game.v<br/>Game Logic"]
    PLL --> JUMP["jump_physics.v<br/>Jump Controller"]
    PLL --> RNG["random.v<br/>RNG"]
    
    BTN[🎮 Push Button] --> JUMP
    SW[🔀 Reset Switch] --> GAME
    SW --> CACTUS
    SW --> JUMP
    
    JUMP -->|up signal| GAME
    RNG -->|random bits| CACTUS
    CACTUS -->|cactus positions| GAME
    CACTUS -->|cactus positions| BIT["bit_stream.v<br/>Pixel Renderer"]
    GAME -->|jump height| BIT
    GAME -->|game_over| BIT
    GAME -->|game_over| SOUND["sound.v<br/>Buzzer"]
    GAME -->|game_over| LED[💡 LED]
    SYNC -->|h/v counters| BIT
    SYNC -->|h/v sync| VGA["🖥️ VGA Monitor"]
    BIT -->|RGB 4-bit| VGA
    SOUND -->|bell| BUZZER[🔊 Buzzer]
    
    style CLK fill:#1a1a2e,stroke:#e94560,color:#fff
    style PLL fill:#16213e,stroke:#0f3460,color:#fff
    style SYNC fill:#0f3460,stroke:#533483,color:#fff
    style GAME fill:#533483,stroke:#e94560,color:#fff
    style JUMP fill:#533483,stroke:#e94560,color:#fff
    style CACTUS fill:#533483,stroke:#e94560,color:#fff
    style RNG fill:#533483,stroke:#e94560,color:#fff
    style BIT fill:#e94560,stroke:#fff,color:#fff
    style SOUND fill:#0f3460,stroke:#533483,color:#fff
    style VGA fill:#1a1a2e,stroke:#e94560,color:#fff
```

---

## ✅ Compilation Results

<div align="center">

<img src="Compile.jpeg" alt="Quartus Prime Compilation Report" width="800">

*Successful compilation in Quartus Prime — Analysis & Synthesis, Fitter, Timing Analysis, and Assembler all passed ✅*

</div>

| Stage | Time |
|-------|------|
| **Compile Design** | 00:03:21 |
| Analysis & Synthesis | 00:02:58 |
| Fitter (Place & Route) | 00:00:14 |
| Assembler | 00:00:03 |
| Timing Analysis | 00:00:04 |
| EDA Netlist Writer | 00:00:02 |

> 💡 The project hierarchy is visible in the Project Navigator: `vga → pll → sync → bit_stream → game → cactus_generator → jump_physics → sound → random`

---

## 📂 Project Structure

```
Final_Dino/
├── 📄 vga.bdf              # Top-level schematic (Block Diagram File)
├── 📄 vga.qpf              # Quartus project file
├── 📄 vga.qsf              # Quartus settings & pin assignments
│
├── 🧩 Verilog Modules
│   ├── sync.v              # VGA sync signal generator (H-Sync, V-Sync, counters)
│   ├── bit_stream.v        # Pixel renderer — sprites, ground, background (~710 KB!)
│   ├── game.v              # Core game logic — jump arc, collision, state machine
│   ├── cactus_generator.v  # Obstacle spawning & scrolling engine
│   ├── jump_physics.v      # Button debounce & jump timing controller
│   ├── random.v            # Pseudo-random number generator (middle-square method)
│   ├── sound.v             # Game-over buzzer pulse generator
│   ├── keyboard.v          # PS/2 keyboard interface (optional input)
│   └── pll.v               # Phase-Locked Loop for VGA pixel clock
│
├── 🖼️ Media
│   ├── img.jpeg            # Screenshot of the game on VGA monitor
│   ├── DE10Lite.jpeg       # Photo of the FPGA board
│   ├── block.jpeg          # Quartus Block Diagram (BDF schematic)
│   ├── Compile.jpeg        # Compilation report (all stages passed)
│   ├── pin.jpeg            # Pin Planner — FPGA pin assignments
│   └── Demo.mp4            # Full gameplay demo video
│
├── 📁 output_files/        # Compiled FPGA bitstream (.sof files)
├── 📁 db/                  # Quartus database (incremental compilation)
├── 📁 incremental_db/      # Quartus incremental database
└── 📁 simulation/          # Simulation configuration files
```

---

## 🧩 Module Deep Dive

### `sync.v` — VGA Timing Generator
Generates the precise horizontal and vertical sync signals required by the VGA protocol. Produces pixel coordinates (`h_count`, `v_count`) and an Enable Area (`EA`) flag that masks pixels outside the visible 1024×768 region.

```
Horizontal: 1024 visible + 24 front porch + 136 sync + 160 back porch = 1344 total
Vertical:   768 visible + 2 front porch + 6 sync + 29 back porch = 805 total
```

### `game.v` — Core Game Engine
The brain of the game. Manages the state machine (idle → running → game over), computes the **parabolic jump trajectory**, and performs **collision detection** between the dinosaur hitbox and cactus positions.

**Jump Physics Formula:**
```
jump_height = L² - (t - L)²
```
Where `L = 14` (half the jump duration). This creates a smooth, symmetric parabolic arc peaking at `L² = 196` pixels.

### `bit_stream.v` — Pixel Renderer (~710 KB)
The largest module — contains **hand-coded pixel-by-pixel sprite data** for multiple dinosaur animation frames and cactus variants. On every pixel clock, it determines whether the current `(h_count, v_count)` falls within a sprite region and outputs the corresponding RGB values.

### `cactus_generator.v` — Obstacle Engine
Scrolls cactus obstacles from right to left across the screen. When a cactus leaves the left edge, it wraps around to the right with a new random offset. The scroll speed **progressively increases** every ~3.6 seconds (180M clock cycles), making the game harder over time.

### `random.v` — Pseudo-Random Generator
Implements a **middle-square method** PRNG with bounded output (0–200). Uses self-squaring with bit extraction to produce varied obstacle spacing.

### `sound.v` — Audio Controller
Generates a timed pulse on the buzzer output when the `game_over` signal is triggered, creating an audible "death" sound effect lasting ~200ms.

### `jump_physics.v` — Input Handler
Detects the **falling edge** of the jump button press (active-low with Schmitt Trigger debouncing), initiates a timed jump sequence, and outputs the `up` signal consumed by `game.v`.

---

## 🚀 Getting Started

### Prerequisites

- **Intel Quartus Prime Lite Edition** (v24.1 or later)
- **USB-Blaster** driver installed for FPGA programming
- **VGA monitor** and cable

### Build & Deploy

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/FPGA-Dino-Game.git
   cd FPGA-Dino-Game
   ```

2. **Open the project in Quartus Prime**
   ```
   File → Open Project → select vga.qpf
   ```

3. **Compile the design**
   ```
   Processing → Start Compilation
   ```
   > ⏱️ Compilation takes ~2-5 minutes depending on your machine.

4. **Program the FPGA**
   ```
   Tools → Programmer → Select the .sof file → Start
   ```

5. **Connect a VGA monitor** and **press the jump button** (KEY0) to start playing!

### Controls

| Input | Action |
|-------|--------|
| **KEY0** (Push Button) | Jump / Start Game |
| **SW0** (DIP Switch) | Reset Game |

---

## 🎮 How to Play

1. **Connect** the DE10-Lite to a VGA monitor
2. **Program** the FPGA with the compiled bitstream
3. **Press KEY0** to start the game — the dinosaur begins running
4. **Press KEY0** to jump over approaching cacti
5. If the dinosaur hits a cactus → **Game Over** (LED lights up, buzzer sounds)
6. **Flip SW0** up and back down to reset and play again

---

## 🔧 Technical Specifications

| Parameter | Value |
|-----------|-------|
| **FPGA Device** | Intel MAX 10 (10M50DAF484C7G) |
| **Clock Frequency** | 50 MHz (board) → PLL-divided for VGA pixel clock |
| **VGA Resolution** | 1024 × 768 @ 60 Hz |
| **Color Depth** | 4-bit per channel (12-bit RGB) |
| **Sprite Resolution** | Dinosaur: ~100×100 px, Cactus: ~50×100 px |
| **Jump Arc Height** | 196 pixels (peak) |
| **Initial Scroll Speed** | ~250 px/sec |
| **Speed Increment** | Every ~3.6 seconds |
| **I/O Standard** | 3.3-V LVTTL |
| **Design Entry** | Mixed (Verilog HDL + Block Diagram) |
| **EDA Simulation** | Questa Intel FPGA (Verilog) |

---

## 📚 What I Learned

- **VGA signal generation** — precise timing for H-Sync and V-Sync at the pixel level
- **Sprite rendering in hardware** — pixel-by-pixel sprite data without frame buffers
- **Finite State Machines** — managing game states (idle, running, game over)
- **Collision detection** — bounding-box intersection in combinational logic
- **Clock domain management** — using PLLs and clock dividers for correct timing
- **Physics in digital logic** — implementing parabolic curves with integer arithmetic
- **FPGA design flow** — from schematic capture to bitstream programming

---

## 🤝 Contributing

Contributions, issues, and feature requests are welcome! Feel free to open an issue or submit a pull request.

Some ideas for future improvements:
- 🐦 Add flying pterodactyl obstacles
- 🌙 Day/Night cycle with color palette switching
- 🏆 Score display on the VGA screen or 7-segment displays
- 🎵 Background music using PWM audio
- 🦕 Ducking mechanic with a second button
- ☁️ Cloud sprites for the background

---

## 📝 License

This project is open source and available under the [MIT License](LICENSE).

---

<div align="center">

### Built with ❤️ and Verilog

*From Chrome to Silicon — one dinosaur at a time* 🦕

**⭐ Star this repo if you found it cool!**

---

### 👨‍💻 Project By

**D. Eswar Pavan Teja** &nbsp;•&nbsp; **Ch. Tanuja Srilakshmi**

---

<sub>DinoSilicon — A project by hardware enthusiasts who wanted to play Chrome Dino without Chrome.</sub>

</div>
