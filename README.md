# FPGA-Based Digital Function Generator (10 Hz – 10 kHz)





https://github.com/user-attachments/assets/715296c2-bbac-46cc-87a0-32c699628b26





A real-time, VHDL digital function generator implemented on a Terasic DE1-SoC (Intel Cyclone V FPGA) paired with an external Texas Instruments TLC7524CN 8-bit multiplying DAC. The system generates sinusoidal and duty-cycle-adjustable PWM waveforms from 10 Hz to 10 kHz with a 3.3V  output swing.


---

## System Architecture

The design follows a top-down modular RTL hierarchy driven by the DE1-SoC's onboard clock (`CLOCK_50`):

* **`TopLevel_logic.vhd`**: Central controller handling synchronous falling-edge push-button detection, a 5-second (250,000,000 Hz -cycle) reset/startup lockout, step-clamped frequency/duty-cycle registers, combinational period division (`50,000,000 / target_frequency`), output multiplexing (`SW[9]`), and 7-segment display routing.
* **`sineWave_core.vhd`**: Synthesizes an 8-bit sinusoidal waveform from a 256-entry hexadecimal ROM lookup table (`SineLookUpTable`), scaling sample dwell timing via `shift_right(period, 8)`.
* **`pwm_core.vhd`**: Generates an 8-bit  (`0x00` / `0xFF`) PWM signal by comparing a period counter against `resize((period / 100) * selected_duty_cycle, 32)`.
* **`doubleDabble.vhd` & `ssegDecoder.vhd`**: Pre-verified laboratory IP scaled to convert a 14-bit binary frequency (`10`–`10,000 Hz`) into 5-digit BCD (`20-bit`) for `HEX0`–`HEX4`, alongside a direct mode indicator on `HEX5` (`S` for Sine, `P` for PWM).


*Top-Level Modular System Block Diagram*
> <img width="8192" height="2297" alt="TLC7524CN Waveform Generation Platform-2026-11-27-095442" src="https://github.com/user-attachments/assets/a6710794-4fa9-4053-aecd-f0d5e235e080" />






*Top-Level Control, Edge & Clamping Flowchart*

> <img width="3441" height="8192" alt="50 MHz Frequency Control Flow-2026-11-27-161439" src="https://github.com/user-attachments/assets/1fe632c4-a1fe-4943-84ab-d3d6f6b8e871" />


---

## Hardware Controls & Pin Mapping

### DE1-SoC User Interface (`SW`, `KEY`, `LEDR`, `HEX`)

| Control / Display | Function | Logic / Behavior |
| :--- | :--- | :--- |
| **`SW[0]`** | Reset / Enable | `0` = Reset & hold outputs low;   `1` = Enable (triggers 5s / 250,000,000-cycle startup lockout before initializing `target_frequency` to `10 Hz`) |
| **`SW[9]`** | Waveform Mode | `0` = Sine Wave (`HEX5` displays `S`); `1` = PWM (`HEX5` displays `P`, enables `KEY[0]` duty-cycle control) |
| **`SW[7]`** | Step Direction | `1` = Increment (`+`); `0` = Decrement (`-`) |
| **`KEY[3]`** | Coarse Frequency Step | 1,000 Hz per falling edge (enforced within `10 Hz` – `10,000 Hz`) |
| **`KEY[2]`** | Medium Frequency Step | 100 Hz per falling edge (enforced within `10 Hz` – `10,000 Hz`) |
| **`KEY[1]`** | Fine Frequency Step | 10 Hz per falling edge (enforced within `10 Hz` – `10,000 Hz`) |
| **`KEY[0]`** | PWM Duty Cycle Step | 10% per falling edge **only when `SW[9] = '1'`** (active in both `SW[7] = '1'` increment and `SW[7] = '0'` decrement directions; clamped `0%`–`100%`) |
| **`LEDR[0, 7, 9]`** | Switch Status | Direct visual indicators mirroring `SW[0]`, `SW[7]`, and `SW[9]` in Logic HIGH(`1`) states|
| **`HEX4`–`HEX0`** | Frequency Readout | Live 5-digit target frequency in Hz (`00010` to `10000`) |

*DE1-SoC Control Mapping*
> <img width="1376" height="768" alt="52902697-d7db-47ef-bd61-6ff1913352d1" src="https://github.com/user-attachments/assets/24ec92bc-415a-4cbc-8d1b-9a22d45623ec" />


### TLC7524CN 8-Bit DAC Interface (`GPIO_0`, Voltage Mode)
3.3V reference on `OUT1`, the 8-bit parallel interface provides a theoretical resolution of 3.3V/256 ≈ 12.89mV/LSB

| DE1-SoC `GPIO_0` Pin | FPGA Pin | TLC7524CN Pin | Signal / Role |
| :--- | :--- | :--- | :--- |
| Pin 1 (`gpio_out[0]`) | `PIN_AC18` | Pin 11 (`DB0`) | Data Bit 0 (LSB) |
| Pin 2 (`gpio_out[1]`) | `PIN_Y17` | Pin 10 (`DB1`) | Data Bit 1 |
| Pin 3 (`gpio_out[2]`) | `PIN_AD17` | Pin 9 (`DB2`) | Data Bit 2 |
| Pin 4 (`gpio_out[3]`) | `PIN_Y18` | Pin 8 (`DB3`) | Data Bit 3 |
| Pin 5 (`gpio_out[4]`) | `PIN_AK16` | Pin 7 (`DB4`) | Data Bit 4 |
| Pin 6 (`gpio_out[5]`) | `PIN_AK18` | Pin 6 (`DB5`) | Data Bit 5 |
| Pin 7 (`gpio_out[6]`) | `PIN_AK19` | Pin 5 (`DB6`) | Data Bit 6 |
| Pin 8 (`gpio_out[7]`) | `PIN_AJ19` | Pin 4 (`DB7`) | Data Bit 7 (MSB) |
| Pin 11 (`VCC5`) | — | Pin 14 (`VDD`) | 5V Logic Supply |
| Pin 29 (`VCC3P3`) | — | Pin 1 (`OUT1`) | 3.3V Voltage-Mode Reference Input |
| Pins 12 & 30 (`GND`) | — | Pins 2, 3, 12, 13 | Common Ground (`OUT2`, `GND`, `CS`, and `WR` tied low for transparent mode) |
| — | — | Pin 15 (`REF`) | Analog Waveform Output to Oscilloscope (`CH1`, 10× probe) |
| — | — | Pin 16 (`RFB`) | Unconnected (`NC`) |


*DE1-SoC to TLC7524CN Wiring Schematic*
> <img width="1416" height="906" alt="download" src="https://github.com/user-attachments/assets/5c1463d7-749d-447f-9ad4-b8fcc49078cc" />


*Physical Hardware Setup*
> <img width="1600" height="995" alt="WhatsApp Image 2026-11-27 at 16 07 47" src="https://github.com/user-attachments/assets/eeac4093-797f-475a-b82e-b6c1de614193" />

## Simulation & Verification

ModelSim testbenches in `Test_Benches/` verify core logic at a 50 MHz clock (`10 ns` half-period / `20 ns` full clock period) using a short active-low reset pulse (`60 ns`) rather than simulating the full 250,000,000-cycle (5 s) startup lockout in `TopLevel_logic.vhd`:

* **`Test_Benches/tb_sinewave.vhd`**: Tests `sineWave_core` with `period_tb` stepped from `5,000` clock ticks (10 kHz, `100 µs` period) to `50,000` clock ticks (1 kHz, `1 ms` period) to verify dynamic frequency changes and 256-sample ROM lookup progression without undefined (`X`/`U`) outputs.
* **`Test_Benches/tb_pwm_core.vhd`**: Tests `pwm_core` at `period_tb = 5,000` clock ticks (10 kHz) while stepping `duty_tb` across `25%`, `50%`, and `75%` in `300 µs` intervals to verify duty-cycle threshold switching.
* **`Test_Benches/tb_dual_wave.vhd`**: Instantiates `sineWave_core` and `pwm_core` together at `period_tb = 5,000` clock ticks (10 kHz) with `duty_tb` stepped across `25%`, `50%`, and `75%` (`300 µs` per step) to verify parallel waveform generation on one timeline.

*ModelSim Sine Period Transition (`tb_sinewave.vhd`)*
> <img width="714" height="319" alt="Screenshot 2026-11-24 222523" src="https://github.com/user-attachments/assets/61656d41-cbfb-4327-b90b-5e04704442c9" />


*ModelSim PWM Duty-Cycle Sweep (`tb_pwm_core.vhd`)*
> <img width="725" height="289" alt="Screenshot 2026-11-24 224111" src="https://github.com/user-attachments/assets/b3567909-1382-43b9-b97c-2822aef5359d" />


*ModelSim Dual-Wave Simulation  (`tb_dual_wave.vhd`)*
> <img width="721" height="270" alt="Screenshot 2026-11-24 225050" src="https://github.com/user-attachments/assets/4ff8ae54-eb42-4267-835c-9c2374d4f5e5" />



## Known Hardware Limitations & Engineering

* **Occasional Display Glitch on Mode/State Switching:** Switching modes or states can occasionally cause a brief display jump or a non-zero units digit because doubleDabble converts inputs over a continuous 14-cycle shift loop without a change-reset handshake, and switches (SW[0], SW[7], SW[9]) are sampled directly without a two-flip-flop synchronizer. In practice, everything settles cleanly right after, so it does not affect normal operation.

* **Testbench and Simulation:** Testbenches bypass the 250,000,000-cycle lockout in TopLevel_logic.vhd and do not test TopLevel_logic button/divider timing directly

---

## Repository Structure

```text
├── src/
│   ├── TopLevel_logic.vhd      # Top-level FSM/control, edge detection, divider, MUX & UI wiring
│   ├── sineWave_core.vhd       # 256-entry ROM sine generator with shift_right(period, 8) scaling
│   ├── pwm_core.vhd            # 8-bit duty-cycle-adjustable PWM generator
│   ├── doubleDabble.vhd        # 14-bit binary to 5-digit (20-bit) BCD converter
│   └── ssegDecoder.vhd         # Active-low 7-segment display decoder
├── Test_Benches
│   ├── tb_sinewave.vhd         # Unit testbench: dynamic period transition (10 kHz -> 1 kHz)
│   ├── tb_pwm_core.vhd         # Unit testbench: duty-cycle sweep (25% -> 50% -> 75% at 10 kHz)
│   └── tb_dual_wave.vhd        # Integration testbench: concurrent sine & PWM core execution
└── docs/
    └── images/                 # Architecture diagrams, ModelSim captures, scope & timing screenshots
