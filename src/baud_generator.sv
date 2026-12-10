
module baud_generator (
    input  logic        clk,
    input  logic        reset,
    input  logic [15:0] divisor,
    output logic        baud_tick
);

    logic [15:0] count;

    always_ff @(posedge clk) begin

        if (reset) begin
            count     <= 0;
            baud_tick <= 0;
        end

        else if (divisor != 0 && count == divisor - 1) begin
            count     <= 0;
            baud_tick <= 1;
        end

        else begin
            count     <= count + 1;
            baud_tick <= 0;
        end

    end

endmodule
