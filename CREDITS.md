# Credits

## Code included in this repository

### Arbiter PUF
- **Author:** Muhammad Shofuwan Anwar ([Shofuuu](https://github.com/Shofuuu))
- **Source:** https://github.com/Shofuuu/arbiter-puf-and-unit-test
- **License:** MIT, as stated in the project's README. The project has no separate license file, so the standard
  MIT text is included in [LICENSES/arbiter-puf-MIT.txt](LICENSES/arbiter-puf-MIT.txt).
- **Files:** `arbiter_puf/unit-test/`, and in `arbiter_puf/rtl/`: `arbiter.v`, `controller.v`, `defined.vh`,
  `delay_path.v`, `dff.v`, `mux2x1.v`, `puf.v`

**My changes:**
- Changed `C_LENGTH` from a parameter to a macro, and added `R_LENGTH`, `STAGES` and `N_XOR`.
- `controller.v`: passes all 8 challenge bytes to the PUF. The original used the value from before the last byte arrived.
- `controller.v`: sends the response unchanged. The original added 1 on each byte shift.
- Updated `arbiter.v`, `delay_path.v` and `puf.v` to use the new macros.

The programs in `arbiter_puf/unit-test/` are unchanged from the original.

**My additions:** `XOR_apuf.v`, `tb_puf.v`, the MATLAB scripts and the constraints file.

### UART receiver and transmitter
- **Source:** nandland.com, https://nandland.com/uart-serial-port-module/
- **Terms:** nandland.com invites reuse of its UART code with credit.
- **Files:** `uart_rx.v` and `uart_tx.v` in `arbiter_puf/rtl/` and `basics/uart_test/`
- **My changes:** default `CLKS_PER_BIT` for a 125 MHz clock at 115200 baud, and `localparam` states in the receiver.

### Zynq "Hello World" template
- **Author:** Advanced Micro Devices, Inc.
- **License:** MIT, see [LICENSES/amd-MIT.txt](LICENSES/amd-MIT.txt)
- **File:** `zynq/zedboard_switch_led/helloworld.c`
- **My changes:** replaced the example program with switch-to-LED code.

## Projects I learned from (code not included)

- [sdReadWrite](https://github.com/vipinkmenon/sdReadWrite) by Vipin K: SD card access on Zynq
- [system-on-chip-labs](https://github.com/mrodriguezalas/system-on-chip-labs) by mrodriguezalas, and the
  [Zynq Book tutorials](http://www.zynqbook.com/download-tuts.html): Zynq LED examples
- Board pin locations come from the PYNQ-Z2 and Nexys A7 master constraint files.

If I have missed or misattributed anything, please open an issue and I will fix it.
