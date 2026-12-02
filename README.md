# Automatic Stamping Machine

An embedded industrial automation project implemented in **8051 (AT89S52) Assembly** that controls a stepper motor via a **ULN2003** driver to perform accurate, repeatable stamping cycles without requiring external position sensors.

---

## Overview

In industrial automation, consistent and repeatable linear motion is essential for stamping, pressing, and marking operations. This project uses open-loop stepper motor control with timed pulse sequences on an 8051 microcontroller to move a stamp downward a fixed number of steps, hold briefly for ink/impression transfer, and return to the exact home position.

### Key Highlights
- **Sensorless Precision:** Achieves accurate, repeatable stroke length (`STEPS_DOWN = 100`, `STEPS_UP = 100`) by counting step pulses rather than relying on limit switches or position sensors.
- **2-Phase Full-Step Drive:** Uses a 4-step full-step sequence (`09H`, `0CH`, `06H`, `03H`) for higher holding and running torque.
- **Operator Controls:**
  - `START` push button (`P3.0`, active LOW) with software debouncing.
  - `STOP` push button (`P3.1`, active LOW) to halt the cycle safely.
  - Status indicator LED (`P2.0`) that illuminates while the machine is active.

---

## Tech Stack & Hardware

| Category | Details |
|---|---|
| **Language** | 8051 Assembly |
| **Microcontroller** | AT89S52 (8051 family), 11.0592 MHz crystal |
| **Motor Driver** | ULN2003 Darlington Array |
| **Actuator** | Unipolar Stepper Motor |

---

## Hardware Pinout

| 8051 Pin | Connection |
|---|---|
| `P1.0 - P1.3` | ULN2003 `IN1 - IN4` (Stepper Coils A, B, C, D) |
| `P3.0` | `START` push button (active LOW to GND) |
| `P3.1` | `STOP` push button (active LOW to GND) |
| `P2.0` | Running indicator LED |

---

## How It Works

1. **Initialization:** Clears motor coils (`P1 = 00H`), turns off the status LED, and configures `START` and `STOP` pins as inputs.
2. **Wait for Start:** Polls `P3.0` with software debouncing; once pressed, turns on the indicator LED.
3. **Stamping Cycle:**
   - **Downward Stroke:** Steps the motor forward `STEPS_DOWN` (100) steps.
   - **Hold:** Pauses for ~0.5 seconds (`100 × 5 ms`) to allow clean stamping/ink transfer.
   - **Upward Stroke:** Steps the motor in reverse `STEPS_UP` (100) steps to return to the starting position.
4. **Repeat / Stop:** Continues cycling until the `STOP` button (`P3.1`) is pressed.

---

## Building & Flashing

1. Assemble `automatic_stamping_machine.asm` using an 8051 assembler (such as **Keil µVision**, **ASEM-51**, or **MCU 8051 IDE**) to generate the `.hex` file.
2. Flash the `.hex` file onto an **AT89S52** microcontroller using an ISP programmer (e.g., USBasp / ProgISP).

---

## Author

**Devadath SB**  
B.Tech. Electronics & Communication Engineering  
Email: devadathsb5663@gmail.com | GitHub: [@Devdeth5663](https://github.com/Devdeth5663)
