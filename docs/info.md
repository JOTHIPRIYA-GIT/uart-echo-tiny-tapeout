
# UART Echo

## How it works

This project implements an 8-bit UART Echo system using SystemVerilog.

The design operates with a 50 MHz clock and a baud rate of 115200 bps using 8-N-1 UART communication.

The UART receiver monitors the RX input pin (ui[0]) and receives serial data one bit at a time. It synchronizes the incoming signal, detects the start bit, and collects the eight data bits.

After receiving a valid byte, the UART transmitter sends the same byte through the TX output pin (uo[0]).

The design uses the following modules:
- baud_generator.sv: Generates UART timing ticks.
- uart_rx.sv: Receives serial data.
- uart_tx.sv: Transmits serial data.
- tiny_tapeout_top.sv: Connects the UART modules to the Tiny Tapeout interface.

## How to test

1.Connect a UART-compatible serial interface to the Tiny Tapeout chip.
2.Connect the UART transmitter (TX) of the serial interface to ui[0] (UART RX).
3.Connect the UART receiver (RX) of the serial interface to uo[0] (UART TX).
4.Ensure a common ground and compatible I/O voltage levels.
5.Configure serial communication to 115200 baud, 8 data bits, no parity, and 1 stop bit (8-N-1).
6.Send an 8-bit byte through the serial interface.
7.Verify that the same byte is received back through UART TX.

The design was simulated in Vivado using a SystemVerilog testbench. The UART functionality was verified successfully by transmitting and receiving the test byte 0xA5.
The design was also tested through the Tiny Tapeout GitHub Actions flow, including RTL testing and GDS generation. Physical testing on a manufactured ASIC has not yet been performed.
## External Hardware

For external UART communication testing, a UART-compatible USB-to-serial adapter or serial host is required.

Connect:
- Adapter TX → `ui[0]` (UART RX)
- Adapter RX → `uo[0]` (UART TX)
- Adapter GND → Common GND

Ensure compatible I/O voltage levels before connecting.

No additional external hardware is required for RTL simulation.
