# FPGA projects

Small digital-circuit projects, from a simple calculator circuit up to a **physical fingerprint for computer chips**
(called a PUF).

You don't need to know anything about FPGAs to read this page. Each idea is explained before it is used, and you can
try the first projects on an ordinary computer with free software and no special hardware.

**On this page**
- [The basics in plain words](#the-basics-in-plain-words)
- [What's in this repository](#whats-in-this-repository)
- [Try it without any hardware](#try-it-without-any-hardware)
- [The basic projects](#the-basic-projects)
- [The Zynq projects](#the-zynq-projects)
- [The arbiter PUF](#the-arbiter-puf)
- [Glossary](#glossary)
- [Credits and license](#credits-and-license)

## The basics in plain words

**What is an FPGA?**
Most chips are finished at the factory and can only do the job they were built for. An FPGA is different: you can
rewire it as often as you like. Think of a box of electronic building bricks that you connect by writing text
instead of using your hands.

**What is Verilog?**
Verilog is the language used here to describe those circuits. It looks like a programming language, but it describes
*parts and wires*, not steps. Everything in the circuit works at the same time, like all the lights in a house,
rather than one line after another.

**How does the text become a real circuit?**

```mermaid
flowchart LR
    A[Verilog files] --> B[Simulation: test on a PC]
    B --> C[Vivado: build the circuit]
    C --> D[Bitstream file]
    D --> E[FPGA board]
```

1. You write the circuit in Verilog.
2. You **simulate** it, which means testing it on your computer before using real hardware.
3. A program called **Vivado** turns it into a **bitstream**, the file that tells the FPGA how to wire itself.
4. You load the bitstream onto a board, and the circuit runs.

## What's in this repository

| Folder | What it does | Needs a board? |
|---|---|---|
| `basics/alu_8bit` | A tiny calculator circuit | No, you can simulate it |
| `basics/adder_subtractor` | Adds and subtracts small numbers | No, you can simulate it |
| `basics/switch_to_led` | A button turns on a light | Nexys A7 |
| `basics/uart_test` | Checks the serial link to a PC | PYNQ-Z2 |
| `zynq/pynq_z2_up_counter` | Counts on the board's lights | PYNQ-Z2 |
| `zynq/zedboard_switch_led` | Switches control the lights | ZedBoard |
| `zynq/sd_card_csv_reader` | Reads a data file from an SD card | Zynq board with an SD slot |
| `arbiter_puf` | A fingerprint for a chip | PYNQ-Z2 |

The file endings tell you what each file is for:

| Ending | Meaning |
|---|---|
| `.v`, `.vh` | Verilog circuit files and shared settings |
| `tb_....v` | A **testbench**: a file that only tests another circuit |
| `.xdc` | **Constraints**: which chip pin connects to which signal |
| `.c`, `.h` | C programs |
| `.m` | MATLAB scripts that run on a PC |

## Try it without any hardware

1. Install [Icarus Verilog](https://github.com/steveicarus/iverilog), a free Verilog simulator.
2. Download this repository (green **Code** button, then **Download ZIP**) and unzip it.
3. Open a terminal in the unzipped folder and run:

```
cd basics/adder_subtractor
iverilog -g2012 -o adder.out Adder_1b.v adder_substractor.v tb_adder_subtractor.v
vvp adder.out
```

You should see lines like these:

```
A=15, B=15, sel=1, Dout= 0, Carry_Borrow=1
A=11, B=12, sel=1, Dout=15, Carry_Borrow=0
A= 5, B=11, sel=1, Dout=10, Carry_Borrow=0
A=10, B= 5, sel=0, Dout=15, Carry_Borrow=0
A=15, B= 8, sel=0, Dout= 7, Carry_Borrow=1
A=10, B=13, sel=0, Dout= 7, Carry_Borrow=1
```

The first line means 15 − 15 = 0 (`sel=1` subtracts, `sel=0` adds). The second is 11 − 12, which should be −1. Four bits
can't show a negative number here, so it wraps around to 15 and `Carry_Borrow=0` warns you.

To run the calculator circuit next, stay in the same terminal and run:

```
cd ../alu_8bit
iverilog -g2012 -o alu.out Alu_8bit.v tb_Alu_8bit.v
vvp alu.out
```

This one uses random inputs and prints them in binary.

## The basic projects

### Adder and subtractor
Adds or subtracts two 4-bit numbers (0 to 15). It is built from four copies of a one-digit adder, `Adder_1b.v`, that
pass a carry to each other, just like adding by hand on paper.

- `sel = 0` adds and `sel = 1` subtracts.
- The result has only 4 bits, so 15 + 8 shows as 7 with `Carry_Borrow = 1` (7 plus a carried 16 is 23).
- When subtracting, `Carry_Borrow = 1` means the answer is not negative.

### 8-bit ALU
An ALU (arithmetic logic unit) is the part of a processor that does the calculating. You give it two 8-bit numbers
(0 to 255) and a 4-bit code that picks the operation:

| Code | Result | Code | Result |
|---|---|---|---|
| `0000` | A + B | `1000` | A AND B |
| `0001` | A − B | `1001` | A OR B |
| `0010` | A × B (lowest 8 bits) | `1010` | A XOR B |
| `0011` | A ÷ B (whole number) | `1011` | A NAND B |
| `0100` | A shifted left | `1100` | A NOR B |
| `0101` | A shifted right | `1101` | A XNOR B |
| `0110` | B shifted left | `1110` | 0 if A > B, otherwise 1 |
| `0111` | B shifted right | `1111` | 0 if A = B, otherwise 1 |

The two comparisons give **0 for "yes"** and 1 for "no". `Cout` is always the carry from A + B, whichever operation you
pick.

### Button to LED
The "hello world" of FPGAs: pressing a button on the Nexys A7 turns on a light. It is the easiest way to check that
your board and Vivado work together.

### UART test
**UART** is a simple way for two devices to talk over two wires, sending one bit at a time. This project sends the same
byte (`0x55`, the letter `U`) to a PC about once a second. If a serial terminal set to 115200 baud shows a steady line of
`U`s, the wiring works. The file is named `uart_64bit_echo.v` because it began as an echo test, but the echo part is
switched off.

## The Zynq projects

A **Zynq** chip has an FPGA and a normal ARM processor in the same package. These three folders contain the **C program
for the processor only**. You also need to build a matching hardware design in Vivado, then run the program from Vitis.

- **Up counter:** counts from 0 to 15 in binary on four lights and starts again. Button 0 resets it. The hardware needs
  one *AXI GPIO* block, with the buttons on channel 1 and the lights on channel 2.
- **Switch to LED:** copies the position of eight switches to eight lights. The hardware needs two *AXI GPIO* blocks, one
  for the lights and one for the switches.
- **SD card reader:** opens `crps.csv` on an SD card and prints each row to the serial terminal. Each row must have an
  index, a challenge and a response, which are explained in the next section.

## The arbiter PUF

### The idea: a fingerprint for chips
Two chips made from the same design are never perfectly identical. Tiny manufacturing differences make some wires in
one chip slightly faster than the same wires in another. Nobody chooses these differences, and nobody can easily copy
them, much like human fingerprints.

A **PUF** (physical unclonable function) turns those differences into numbers. This can help to:
- recognise a genuine chip and spot a fake
- create a secret key when it is needed, instead of storing it where it could be stolen

### How this one works: a race
1. One signal is sent into **two paths** at the same moment.
2. The paths go through **64 crossing points**. At each one, the signals either go straight on or swap paths.
3. A 64-bit number called the **challenge** decides what happens at each crossing: 1 is straight, 0 is swap.
4. At the end, a small circuit called the **arbiter** checks which signal arrived first and answers 0 or 1.

```mermaid
flowchart LR
    S[Start signal] --> A[Path 1]
    S --> B[Path 2]
    A --> X[64 crossing points]
    B --> X
    C[64-bit challenge] --> X
    X --> R{Which one came first?}
    R --> O[0 or 1]
```

One race gives one bit. This design runs **64 races side by side**, so each challenge gives a 64-bit **response**. A
challenge and its response together are called a **challenge-response pair (CRP)**.

The two paths are *meant* to be equally fast. The winner is decided by tiny differences in the chip and in how Vivado
places the wires.

### What each file does

| File in `arbiter_puf` | Job |
|---|---|
| `rtl/mux2x1.v` | Half of one crossing point |
| `rtl/delay_path.v` | The two paths with all 64 crossings |
| `rtl/dff.v` | The arbiter that remembers who came first |
| `rtl/arbiter.v` | One complete race (one response bit) |
| `rtl/puf.v` | 64 races side by side |
| `rtl/uart_rx.v`, `rtl/uart_tx.v` | Receive from and send to the PC |
| `rtl/controller.v` | The top file: receives a challenge, runs the PUF, sends the response |
| `rtl/defined.vh` | Settings such as the number of bits |
| `rtl/XOR_apuf.v` | Optional **XOR PUF**: combines several PUFs to make the answers harder to predict |
| `constraints/pynq_z2.xdc` | Pin connections for the PYNQ-Z2 |
| `sim/tb_puf.v` | Simulation test |
| `matlab/` | Scripts that collect and check CRPs |
| `unit-test/` | The original author's PC program (see the note below) |

### Run it on a PYNQ-Z2
You need a PYNQ-Z2 board, Vivado, MATLAB R2019b or newer, and a **3.3 V** USB-UART adapter. A 5 V adapter can damage the
board.

1. In Vivado, create a project for the PYNQ-Z2. Add everything in `rtl` as design sources and
   `constraints/pynq_z2.xdc` as constraints.
2. Set `controller` as the top module, generate the bitstream and program the board.
3. Connect the adapter:

   | Adapter | PYNQ-Z2 |
   |---|---|
   | TX | Arduino header pin 0 (chip pin T14) |
   | RX | Arduino header pin 1 (chip pin U12) |
   | GND | GND |

4. Open `matlab/collect_crps.m`. Set `PORT` to your adapter's port, for example `"COM8"`. Change `NUM_CH` to `100` for a
   first try, because the default of 100,000 takes a long time.
5. Run the script. It sends random challenges and saves the answers to a CSV file.
6. To see how repeatable the answers are, open `matlab/check_bit_error_rate.m`, set `INPUT_CSV` to the file you just
   made, and run it.

### Understanding the results
- **Bit error rate (BER):** ask the same question twice and a few bits may change because of temperature, voltage or
  noise. The BER is the percentage of bits that changed. Lower is better, and 0% means the answers were identical.
- **Different boards should disagree:** the same challenge on another board should give a different response. That
  difference is the fingerprint.

### Limits to know about
- **Simulation can't show a real fingerprint.** On a computer both paths are exactly equal, so `tb_puf.v` only checks
  that the circuit is connected properly.
- **This is for learning, not for protecting real secrets.** Researchers have shown that simple arbiter PUFs can be
  predicted with machine learning once enough CRPs are known.
- **Placement matters on an FPGA.** Vivado may route the two paths unevenly, which makes some bits always 0 or always 1.
- **`unit-test/` needs changes before it works with this design.** The original program is set up for 128-bit data and
  9600 baud. This version uses 64 bits and 115200 baud, so use the MATLAB scripts instead.
- **The XOR PUF isn't connected by default.** To use it, set `N_XOR` in `defined.vh` and replace `puf` with `xor_puf` in
  `controller.v`.

## Glossary

| Word | Meaning |
|---|---|
| **Bit** | A single 0 or 1 |
| **Bitstream** | The file that tells an FPGA how to wire itself |
| **Baud** | Speed of a serial link, in bits per second here |
| **Challenge** | The number you send to a PUF |
| **Clock** | A signal that ticks steadily and keeps a circuit in step |
| **CRP** | Challenge-response pair: a question and its answer |
| **GPIO** | Pins used for simple things such as lights and buttons |
| **LED** | A small light |
| **Module** | One building block of a Verilog circuit |
| **Response** | The number a PUF sends back |
| **Vivado / Vitis** | AMD's programs for building the circuit / writing the processor's software |

## Credits and license

The arbiter PUF is based on
[arbiter-puf-and-unit-test](https://github.com/Shofuuu/arbiter-puf-and-unit-test) by Muhammad Shofuwan Anwar, and the
UART modules come from [nandland.com](https://nandland.com/uart-serial-port-module/). [CREDITS.md](CREDITS.md) lists
every source, its license and what I changed.

My own code is under the [MIT License](LICENSE). Code from other authors keeps its own license.
