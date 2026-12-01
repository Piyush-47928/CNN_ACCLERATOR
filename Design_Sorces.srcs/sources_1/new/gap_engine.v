`timescale 1ns / 1ps

module gap_engine(
    input wire clk,
    input wire reset,
    input wire enable,
    input wire signed [7:0] input0,
    input wire signed [7:0] input1,
    input wire signed [7:0] input2,
    input wire signed [7:0] input3,
    output reg signed [31:0] output_data,
    output reg done
);
    reg signed [31:0] sum;
    always @(posedge clk) begin
        if (reset) begin
            output_data <= 32'sd0;
            done <= 1'b0;
        end
        else begin
            done <= 1'b0;
            if (enable) begin
                sum = input0 + input1+ input2+ input3;
                output_data <= sum / 4;
                done <= 1'b1;
            end
        end
    end
endmodule