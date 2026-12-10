
`default_nettype none

module tt_um_jothipriya_git_uart_echo (
    input  logic       clk,
    input  logic       rst_n,
    input  logic       ena,
    input  logic [7:0] ui_in,
    output logic [7:0] uo_out,
    input  logic [7:0] uio_in,
    output logic [7:0] uio_out,
    output logic [7:0] uio_oe
);

    logic reset;
    logic baud_tick;
    logic baud_x16_tick;

    logic [7:0] rx_data;
    logic rx_valid;
    logic rx_busy;
    logic framing_error;
    logic parity_error;

    logic tx_start;
    logic tx_busy;
    logic tx_done;
    logic tx_pin;

    assign reset = ~rst_n | ~ena;

    // 50 MHz / 434 = approximately 115200 baud
    baud_generator tx_baud (
        .clk(clk),
        .reset(reset),
        .divisor(16'd434),
        .baud_tick(baud_tick)
    );

    // 50 MHz / 27 = approximately 16 times 115200 baud
    baud_generator rx_baud (
        .clk(clk),
        .reset(reset),
        .divisor(16'd27),
        .baud_tick(baud_x16_tick)
    );

    uart_rx receiver (
        .clk(clk),
        .reset(reset),
        .baud_x16_tick(baud_x16_tick),
        .rx(ui_in[0]),
        .parity_mode(2'b00),
        .rx_data(rx_data),
        .rx_valid(rx_valid),
        .rx_busy(rx_busy),
        .framing_error(framing_error),
        .parity_error(parity_error)
    );

    always_ff @(posedge clk) begin
        if (reset)
            tx_start <= 1'b0;
        else
            tx_start <= rx_valid;
    end

    uart_tx transmitter (
        .clk(clk),
        .reset(reset),
        .baud_tick(baud_tick),
        .tx_start(tx_start),
        .tx_data(rx_data),
        .parity_mode(2'b00),
        .tx(tx_pin),
        .tx_busy(tx_busy),
        .tx_done(tx_done)
    );

    assign uo_out[0] = tx_pin;
    assign uo_out[7:1] = 7'b0;

    assign uio_out = 8'b0;
    assign uio_oe  = 8'b0;

    logic unused;
    assign unused = &{uio_in, rx_busy, framing_error,
                      parity_error, tx_busy, tx_done, 1'b0};

endmodule

`default_nettype wire
