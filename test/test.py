
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import Timer

BIT_TIME = 8680


async def send_uart_byte(dut, data):
    dut.ui_in.value = 0
    await Timer(BIT_TIME, unit="ns")

    for i in range(8):
        dut.ui_in.value = (data >> i) & 1
        await Timer(BIT_TIME, unit="ns")

    dut.ui_in.value = 1
    await Timer(BIT_TIME, unit="ns")


async def receive_uart_byte(dut, expected):
    while (int(dut.uo_out.value) & 1) == 1:
        await Timer(100, unit="ns")

    await Timer(BIT_TIME // 2, unit="ns")

    assert (int(dut.uo_out.value) & 1) == 0, \
        "TX start bit error"

    received = 0

    for i in range(8):
        await Timer(BIT_TIME, unit="ns")
        bit_value = int(dut.uo_out.value) & 1
        received |= bit_value << i

    await Timer(BIT_TIME, unit="ns")

    assert (int(dut.uo_out.value) & 1) == 1, \
        "TX stop bit error"

    assert received == expected, \
        f"Expected {expected:02X}, received {received:02X}"

    dut._log.info(f"PASS: UART transmitted {received:02X} correctly!")


@cocotb.test()
async def test_project(dut):
    dut._log.info("Starting UART Echo Test")

    clock = Clock(dut.clk, 20, unit="ns")
    cocotb.start_soon(clock.start())

    dut.ena.value = 1
    dut.ui_in.value = 1
    dut.uio_in.value = 0
    dut.rst_n.value = 0

    await Timer(200, unit="ns")

    dut.rst_n.value = 1
    await Timer(200, unit="ns")

    dut._log.info("Sending byte A5")

    receiver_task = cocotb.start_soon(
        receive_uart_byte(dut, 0xA5)
    )

    await send_uart_byte(dut, 0xA5)
    await receiver_task

    dut._log.info("UART ECHO TEST PASSED!")
