# UART Echo – Tiny Tapeout

![GDS](../../workflows/gds/badge.svg)
![Docs](../../workflows/docs/badge.svg)
![Test](../../workflows/test/badge.svg)
![FPGA](../../workflows/fpga/badge.svg)

## Project Overview

**UART Echo** is a digital hardware design implemented using SystemVerilog for the Tiny Tapeout platform.

The design receives an 8-bit serial data byte through the UART receiver and transmits the same byte back through the UART transmitter.

It operates with a 50 MHz clock and a UART baud rate of 115200.

## Features

- UART serial data reception
- 8-bit data transmission
- UART echo functionality
- 115200 baud rate
- SystemVerilog RTL implementation
- Designed for a 1×1 Tiny Tapeout tile

## How It Works

1. The UART receiver receives serial data through the RX input.
2. The received 8-bit byte is processed by the design.
3. The UART transmitter sends the same byte through the TX output.
4. This creates a UART loopback-style echo operation.

## Pin Configuration

| Tiny Tapeout Pin | Function |
|---|---|
| `ui[0]` | UART RX |
| `uo[0]` | UART TX |
| `ui[7:1]` | Unused |
| `uo[7:1]` | Unused |
| `uio[7:0]` | Unused |

## Design Specifications

| Parameter | Value |
|---|---|
| Design name | UART Echo |
| Language | SystemVerilog |
| Clock frequency | 50 MHz |
| Baud rate | 115200 |
| Data width | 8 bits |
| Tile size | 1×1 |
| Top module | `tt_um_jothipriya_git_uart_echo` |

## Source Files

- `baud_generator.sv` – Generates UART timing ticks.
- `uart_rx.sv` – Receives UART serial data.
- `uart_tx.sv` – Transmits UART serial data.
- `tiny_tapeout_top.sv` – Top-level Tiny Tapeout module.

## Testing and Verification

The design was tested using a Cocotb-based testbench.

The UART test successfully verified transmission of the test byte `0xA5`.

The GitHub Actions test and GDS workflows completed successfully for the latest tested revision.

## Tools and Technologies

- SystemVerilog
- Xilinx Vivado
- Cocotb
- Icarus Verilog
- LibreLane
- GitHub Actions
- Tiny Tapeout

## About Tiny Tapeout

Tiny Tapeout is an educational project that makes it easier to design and manufacture small digital and analog circuits on real silicon.

- [Tiny Tapeout Website](https://tinytapeout.com/)
- [Tiny Tapeout Documentation](https://tinytapeout.com/)
- [Submit a Design](https://app.tinytapeout.com/)
- [Tiny Tapeout FAQ](https://tinytapeout.com/faq/)

---

**Author:** JOTHIPRIYA-GIT

**Project:** UART Echo
