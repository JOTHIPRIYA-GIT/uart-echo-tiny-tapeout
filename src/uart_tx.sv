
module uart_tx (
    input  logic       clk,
    input  logic       reset,
    input  logic       baud_tick,
    input  logic       tx_start,
    input  logic [7:0] tx_data,
    input  logic [1:0] parity_mode,
    output logic       tx,
    output logic       tx_busy,
    output logic       tx_done
);

    typedef enum logic [2:0] {
        IDLE, START, DATA, PARITY, STOP
    } state_t;

    state_t state;

    logic [7:0] shift_reg;
    logic [2:0] bit_count;
    logic parity_bit;

    always_ff @(posedge clk) begin
        if (reset) begin
            state      <= IDLE;
            shift_reg  <= 8'd0;
            bit_count  <= 3'd0;
            parity_bit <= 1'b0;
            tx         <= 1'b1;
            tx_busy    <= 1'b0;
            tx_done    <= 1'b0;
        end else begin
            tx_done <= 1'b0;

            case (state)

                IDLE: begin
                    tx      <= 1'b1;
                    tx_busy <= 1'b0;

                    if (tx_start) begin
                        shift_reg <= tx_data;
                        bit_count <= 3'd0;

                        if (parity_mode == 2'b01)
                            parity_bit <= ^tx_data;
                        else if (parity_mode == 2'b10)
                            parity_bit <= ~^tx_data;

                        tx_busy <= 1'b1;
                        state   <= START;
                    end
                end

                // Begin start bit on a baud tick
                START: begin
                    if (baud_tick) begin
                        tx    <= 1'b0;
                        state <= DATA;
                    end
                end

                // Send 8 data bits, LSB first
                DATA: begin
                    if (baud_tick) begin
                        tx        <= shift_reg[0];
                        shift_reg <= {1'b0, shift_reg[7:1]};

                        if (bit_count == 3'd7) begin
                            if (parity_mode == 2'b01 ||
                                parity_mode == 2'b10)
                                state <= PARITY;
                            else
                                state <= STOP;
                        end else begin
                            bit_count <= bit_count + 1'b1;
                        end
                    end
                end

                PARITY: begin
                    if (baud_tick) begin
                        tx    <= parity_bit;
                        state <= STOP;
                    end
                end

                STOP: begin
                    if (baud_tick) begin
                        tx      <= 1'b1;
                        tx_busy <= 1'b0;
                        tx_done <= 1'b1;
                        state   <= IDLE;
                    end
                end

                default: begin
                    state   <= IDLE;
                    tx      <= 1'b1;
                    tx_busy <= 1'b0;
                end

            endcase
        end
    end

endmodule
