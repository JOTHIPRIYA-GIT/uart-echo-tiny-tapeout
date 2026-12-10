
module uart_rx (
    input  logic       clk,
    input  logic       reset,
    input  logic       baud_x16_tick,
    input  logic       rx,
    input  logic [1:0] parity_mode,

    output logic [7:0] rx_data,
    output logic       rx_valid,
    output logic       rx_busy,
    output logic       framing_error,
    output logic       parity_error
);

    typedef enum logic [2:0] {
        IDLE,
        START,
        DATA,
        PARITY,
        STOP
    } state_t;

    state_t state;

    logic rx_sync1;
    logic rx_sync2;

    logic [3:0] sample_count;
    logic [2:0] bit_count;

    logic [7:0] shift_reg;
    logic parity_bad;

    // Synchronize asynchronous RX input
    always_ff @(posedge clk) begin
        if (reset) begin
            rx_sync1 <= 1'b1;
            rx_sync2 <= 1'b1;
        end
        else begin
            rx_sync1 <= rx;
            rx_sync2 <= rx_sync1;
        end
    end

    // UART receiver state machine
    always_ff @(posedge clk) begin

        if (reset) begin
            state         <= IDLE;
            sample_count  <= 0;
            bit_count     <= 0;
            shift_reg     <= 0;
            rx_data       <= 0;
            rx_valid      <= 0;
            rx_busy       <= 0;
            framing_error <= 0;
            parity_error  <= 0;
            parity_bad    <= 0;
        end

        else begin
            rx_valid      <= 0;
            framing_error <= 0;
            parity_error  <= 0;

            case (state)

                // Wait for start bit
                IDLE: begin
                    rx_busy <= 0;

                    if (rx_sync2 == 0) begin
                        state        <= START;
                        sample_count <= 0;
                        parity_bad   <= 0;
                        rx_busy      <= 1;
                    end
                end

                // Confirm start bit at its midpoint
                START: begin
                    if (baud_x16_tick) begin

                        if (sample_count == 7) begin
                            sample_count <= 0;

                            if (rx_sync2 == 0) begin
                                state     <= DATA;
                                bit_count <= 0;
                            end
                            else begin
                                state   <= IDLE;
                                rx_busy <= 0;
                            end

                        end
                        else begin
                            sample_count <= sample_count + 1'b1;
                        end

                    end
                end

                // Receive 8 data bits, LSB first
                DATA: begin
                    if (baud_x16_tick) begin

                        if (sample_count == 15) begin
                            sample_count <= 0;

                            shift_reg[bit_count] <= rx_sync2;

                            if (bit_count == 7) begin

                                if (parity_mode == 2'b01 ||
                                    parity_mode == 2'b10)
                                    state <= PARITY;
                                else
                                    state <= STOP;

                            end
                            else begin
                                bit_count <= bit_count + 1'b1;
                            end

                        end
                        else begin
                            sample_count <= sample_count + 1'b1;
                        end

                    end
                end

                // Check parity bit
                PARITY: begin
                    if (baud_x16_tick) begin

                        if (sample_count == 15) begin
                            sample_count <= 0;

                            if (parity_mode == 2'b01) begin
                                if (rx_sync2 != ^shift_reg)
                                    parity_bad <= 1'b1;
                            end
                            else if (parity_mode == 2'b10) begin
                                if (rx_sync2 != ~^shift_reg)
                                    parity_bad <= 1'b1;
                            end

                            state <= STOP;

                        end
                        else begin
                            sample_count <= sample_count + 1'b1;
                        end

                    end
                end

                // Check stop bit
                STOP: begin
                    if (baud_x16_tick) begin

                        if (sample_count == 15) begin
                            sample_count <= 0;
                            state        <= IDLE;
                            rx_busy      <= 0;

                            if (rx_sync2 == 1'b1) begin

                                if (parity_bad == 0) begin
                                    rx_data  <= shift_reg;
                                    rx_valid <= 1'b1;
                                end
                                else begin
                                    parity_error <= 1'b1;
                                end

                            end
                            else begin
                                framing_error <= 1'b1;
                            end

                        end
                        else begin
                            sample_count <= sample_count + 1'b1;
                        end

                    end
                end

                default: begin
                    state   <= IDLE;
                    rx_busy <= 0;
                end

            endcase
        end
    end

endmodule
