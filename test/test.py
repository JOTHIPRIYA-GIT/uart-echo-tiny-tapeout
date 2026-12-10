
# SPDX-FileCopyrightText: © 2024 Tiny Tapeout
# SPDX-License-Identifier: Apache-2.0

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import Timer

BIT_TIME = 8680


async def send_uart_byte(dut, data):

    # Start bit
    dut.ui_in.value = 0
    await Timer(BIT_TIME, unit="ns")

    # Send 8 data bits, LSB first
    for i in range(8):
        bit = (data >> i) & 1
        dut.ui_in.value = bit
        dut._log.info(f"TX INPUT bit[{i}] = {bit}")
        await Timer(BIT_TIME, unit="ns")

    # Stop bit
    dut.ui_in.value = 1
    await Timer(BIT_TIME, unit="ns")


async def monitor_rx_bits(dut):

    rx = dut.user_project.receiver
    logged_bits = set()

    while True:
        await Timer(10, unit="ns")

        state = int(rx.state.value)
        sample_count = int(rx.sample_count.value)
        bit_count = int(rx.bit_count.value)

        # DATA state = 2
        if state == 2 and sample_count == 15:
            if bit_count not in logged_bits:
                bit_value = int(rx.rx_sync2.value)

                dut._log.info(
                    f"RX SAMPLE bit[{bit_count}] = {bit_value}"
                )

                logged_bits.add(bit_count)

        if int(rx.rx_valid.value) == 1:
            rx_value = int(rx.rx_data.value)

            dut._log.info(
                f"DEBUG: RX captured = {rx_value:02X}"
            )
            return


async def receive_uart_byte(dut, expected):

    # Wait for TX to become LOW
    while (int(dut.uo_out.value) & 1) == 1:
        await Timer(100, unit="ns")

    # Check start bit
    await Timer(BIT_TIME // 2, unit="ns")

    assert (int(dut.uo_out.value) & 1) == 0, \
        "TX start bit error"

    received = 0

    # Read 8 data bits
    for i in range(8):
        await Timer(BIT_TIME, unit="ns")

        bit_value = int(dut.uo_out.value) & 1
        received |= bit_value << i

    # Check stop bit
    await Timer(BIT_TIME, unit="ns")

    assert (int(dut.uo_out.value) & 1) == 1, \
        "TX stop bit error"

    assert received == expected, \
        f"Expected {expected:02X}, received {received:02X}"

    dut._log.info(
        f"PASS: UART transmitted {received:02X} correctly!"
    )


@cocotb.test()
async def test_project(dut):

    dut._log.info("Starting UART Echo Test")

    # Generate 50 MHz clock
    clock = Clock(dut.clk, 20, unit="ns")
    cocotb.start_soon(clock.start())

    # Reset
    dut.ena.value = 1
    dut.ui_in.value = 1
    dut.uio_in.value = 0
    dut.rst_n.value = 0

    await Timer(200, unit="ns")

    dut.rst_n.value = 1

    await Timer(200, unit="ns")

    dut._log.info("Sending byte A5")

    # Start monitoring and TX receiver
    monitor_task = cocotb.start_soon(monitor_rx_bits(dut))

    receiver_task = cocotb.start_soon(
        receive_uart_byte(dut, 0xA5)
    )

    # Send A5
    await send_uart_byte(dut, 0xA5)

    # Wait for RX debug output
    await monitor_task

    # Verify transmitted byte
    await receiver_task

    dut._log.info("UART ECHO TEST PASSED!")
