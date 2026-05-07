# Road Fighter FPGA Game

A classic arcade-style road racing game implemented in Verilog on the Basys3 FPGA board. Navigate your car through traffic, avoid collisions, and experience the thrill of high-speed racing!

## 🎮 Project Overview

This project brings the retro "Road Fighter" arcade game to an FPGA platform, featuring:
- **Real-time VGA display output** (640x480 resolution)
- **Player car control** with left/right movement
- **Rival AI cars** with random spawn patterns
- **Collision detection** with game state management
- **Scrolling background** for dynamic road effect
- **Button-controlled gameplay** using Basys3 board inputs

## 📋 Features

| Feature | Description |
|---------|-------------|
| **Car Movement** | Control your car left/right using buttons (BTNL/BTNR) |
| **Rival AI** | Randomly appearing cars come down the road toward you |
| **Collision Detection** | Game detects when your car hits a rival vehicle |
| **Scrolling Road** | Continuous background scroll creates motion illusion |
| **Game Reset** | Center button (BTNC) resets the game state |
| **Sprite Rendering** | Efficient ROM-based graphics for cars and background |

## 🛠️ Hardware Requirements

- **Basys3 FPGA Board** (Artix-7)
- **VGA Display** (compatible with standard VGA connector)
- **USB Cable** (for programming and power)

## 📁 Project Structure

```
Road-Fighter-FPGA-Game/
├── Display_sprite.v          # Main display controller & sprite rendering
├── car_control_fsm.v         # Finite state machine for car logic & collision detection
├── bg_scroll_counter.v       # Background scrolling animation module
├── lfsr_8.v                  # 8-bit Linear Feedback Shift Register (random number generator)
├── basys3.xdc                # Hardware constraints for Basys3 board
├── tb_lab8part3.v            # Testbench for car control FSM
└── README.md                 # This file
```

## 🔧 Module Descriptions

### Display_sprite.v
Main display controller that:
- Manages VGA output timing and signal generation
- Renders background road, player car, and rival cars
- Handles sprite composition (layering: rival > player > background)
- Interfaces with ROM modules for sprite data
- Coordinates collision detection with game state

**Key Parameters:**
- `pixel_counter_width`: VGA pixel counter width (10-bit)
- `OFFSET_BG_X/Y`: Background offset position on screen
- Sprite dimensions: 14×16 pixels for cars, 160×240 for background

### car_control_fsm.v
Finite State Machine controlling game logic:
- **States:** START → IDLE → LEFT_CAR/RIGHT_CAR ↔ COLLIDE
- Player car movement with debouncing
- Rival car spawning and movement
- Collision boundary detection
- Button debouncing to prevent jitter

**Key Parameters:**
- `LEFT_BOUNDARY / RIGHT_BOUNDARY`: Car movement constraints (244-318 pixels)
- `SLOW_LIMIT`: Clock cycles between car movements (1,500,000)
- `DEBOUNCE_LIMIT`: Button debounce threshold (100,000 cycles)
- `RIVAL_FRAME_LIMIT`: Rival car update rate (1,000,000 cycles)

### bg_scroll_counter.v
Handles background scrolling animation:
- Increments scroll offset at fixed intervals
- Wraps around at background height boundary
- Pauses scrolling on collision
- Creates illusion of forward motion

**Key Parameters:**
- `bg_height`: Background tile height (240 pixels)
- `SCROLL_LIMIT`: Cycles between scroll increments (400,000)

### lfsr_8.v
8-bit Linear Feedback Shift Register:
- Generates pseudo-random numbers
- Used for rival car spawn positions
- Provides non-deterministic gameplay

## 🎮 Game Controls

| Button | Function |
|--------|----------|
| **BTNL** | Move player car LEFT |
| **BTNR** | Move player car RIGHT |
| **BTNC** | RESET game state |

## 🚀 Getting Started

### Prerequisites
- Xilinx Vivado or ISE Design Suite
- Basys3 board connected via USB

### Build & Deploy Steps

1. **Create a new Vivado project:**
   - Open Vivado → Create Project
   - Select Artix-7 FPGA (Basys3)
   - Add all `.v` files to the project

2. **Add constraints:**
   - Right-click on `basys3.xdc` → Set as constraints file

3. **Synthesize & Implement:**
   - Run Synthesis
   - Run Implementation

4. **Generate and program:**
   - Generate Bitstream
   - Connect Basys3 board via USB
   - Program Device

5. **Connect VGA display:**
   - Connect VGA monitor to Basys3 VGA port
   - Power on the board
   - See your game on screen!

## 📊 Simulation & Testing

Run the testbench to verify FSM logic:

```bash
# In Vivado:
1. Add tb_lab8part3.v as a simulation source
2. Run Simulation
3. Run for ~100µs to see state transitions
```

The testbench simulates:
- Game reset (BTNC)
- Right car movement
- Left car movement
- Collision scenarios

## 🎯 Game Mechanics

### Objective
Navigate your car down the road while avoiding rival vehicles. The game tests your reflexes as rival cars appear randomly and approach from the distance.

### Scoring & Game State
- **Collision Detected:** Game enters COLLIDE state (rivals stop moving, background freezes)
- **Reset:** Press BTNC to restart and clear collision state
- **Continuous Play:** Infinite gameplay loop until collision

### Physics & Timing
- **Car Movement:** ~1.5M clock cycles between moves (smooth at 100MHz)
- **Debounce:** 100K cycles to prevent button noise
- **Rival Spawn:** Random positions at 1M cycle intervals
- **Scroll Speed:** Background updates every 400K cycles

## 📍 Implementation Notes

### Memory Footprint
- Background ROM: 160 × 240 × 12-bit = ~460KB
- Car ROMs: 14 × 16 × 12-bit × 2 = ~6.7KB
- Total: Minimal FPGA resource usage

### Timing Constraints
- **Clock:** 100 MHz (Basys3 standard)
- **VGA Output:** 60 Hz refresh rate
- **Pixel Clock:** 25 MHz (generated from main clock)

### Sprite Layering
Priority (top to bottom):
1. **Rival car** (drawn first)
2. **Player car** (drawn second)
3. **Background** (drawn last, visible through transparent pixels)

## 🔍 Troubleshooting

| Issue | Solution |
|-------|----------|
| No display output | Check VGA cable, verify Basys3 USB power |
| Car won't move | Verify button connections, check debounce timing |
| Collision detection not working | Review boundary parameters in `car_control_fsm.v` |
| Background not scrolling | Check `SCROLL_LIMIT` parameter in `bg_scroll_counter.v` |
| Garbled graphics | Verify ROM data is correctly loaded, check address calculations |

## 🚀 Future Enhancements

- [ ] Score/Lives tracking with 7-segment display
- [ ] Sound effects using speaker output
- [ ] Multiple difficulty levels
- [ ] Speedometer using analog output
- [ ] Network multiplayer (2 players on same board)
- [ ] More sprite variations
- [ ] Lane-based movement for more lanes
- [ ] Power-ups and obstacles

## 📝 Technical Specifications

| Spec | Value |
|------|-------|
| FPGA | Artix-7 (Basys3) |
| Language | Verilog |
| Resolution | 640×480 @ 60Hz |
| Bit Depth | 12-bit color (4-4-4 RGB) |
| Main Clock | 100 MHz |
| Pixel Clock | 25 MHz |
| Total Lines of Code | ~500 (Verilog) |

## 📚 References

- Basys3 Board Documentation: https://reference.digilentinc.com/reference/programmable-logic/basys-3/
- Xilinx Vivado Design Suite: https://www.xilinx.com/products/design-tools/vivado.html
- VGA Timing Standards: http://tinyvga.com/vga-timing/640x480@60Hz

## 👨‍💻 Author

Created as an FPGA design learning project.

## 📄 License

Open source - Feel free to modify and learn from this project!

---

**Happy Racing! 🏎️💨**

For questions or improvements, please refer to the source code comments or reach out to the development team.
