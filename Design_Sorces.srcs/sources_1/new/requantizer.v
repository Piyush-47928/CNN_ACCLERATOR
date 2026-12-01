`timescale 1ns / 1ps

module requantizer (
    input  wire               clk,
    input  wire               reset,
    input  wire               start,
    input  wire signed [31:0] accumulator,
    input  wire signed [31:0] bias,
    input  wire        [4:0]  shift_amount,
    output reg  signed [7:0]  result,
    output reg                done
);
    function signed [7:0] requantize_value;
        input signed [31:0] acc;
        input signed [31:0] bias_value;
        input        [4:0]  shift_value;
        reg signed [32:0] sum;
        reg signed [33:0] magnitude;
        reg signed [33:0] scaled_magnitude;
        reg signed [33:0] scaled_value;
        reg signed [33:0] rounding_offset;
        begin
            sum = {acc[31], acc} +
                  {bias_value[31], bias_value};
            if (sum < 0)
                magnitude = -$signed({sum[32], sum});
            else
                magnitude = $signed({sum[32], sum});
            if (shift_value != 0) begin
                rounding_offset =
                    34'sd1 <<< (shift_value - 1'b1);
                scaled_magnitude =
                    (magnitude + rounding_offset) >>> shift_value;
            end
            else begin
                scaled_magnitude = magnitude;
            end
            if (sum < 0)
                scaled_value = -scaled_magnitude;
            else
                scaled_value = scaled_magnitude;
            if (scaled_value > 34'sd127)
                requantize_value = 8'sd127;
            else if (scaled_value < -34'sd128)
                requantize_value = -8'sd128;
            else
                requantize_value = scaled_value[7:0];
        end
    endfunction
    always @(posedge clk) begin
        if (reset) begin
            result <= 8'sd0;
            done   <= 1'b0;
        end
        else begin
            done <= 1'b0;

            if (start) begin
                result <= requantize_value(
                    accumulator,
                    bias,
                    shift_amount
                );
                done <= 1'b1;
            end
        end
    end
endmodule