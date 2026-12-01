`timescale 1ns / 1ps

module pointwise_conv_engine(
    input wire clk,
    input wire reset,
    input wire enable,
    input wire signed [7:0] input0,
    input wire signed [7:0] input1,
    input wire signed [7:0] weight00,
    input wire signed [7:0] weight01,
    input wire signed [7:0] weight10,
    input wire signed [7:0] weight11,
    input wire signed [31:0] bias0,
    input wire signed [31:0] bias1,
    output reg signed [31:0] output0,
    output reg signed [31:0] output1,
    output reg done
);
    reg signed [15:0] product00;
    reg signed [15:0] product01;
    reg signed [15:0] product10;
    reg signed [15:0] product11;
    reg signed [31:0] sum0;
    reg signed [31:0] sum1;
    always @(posedge clk) begin
        if (reset) begin
            output0 <= 32'sd0;
            output1 <= 32'sd0;
            done <= 1'b0;
        end
        else begin
            done <= 1'b0;
            if (enable) begin
                product00 = input0 * weight00;
                product01 = input1 * weight01;
                product10 = input0 * weight10;
                product11 = input1 * weight11;
                sum0 = bias0 + product00 + product01;
                sum1 = bias1+ product10 + product11;
                output0 <= sum0;
                output1 <= sum1;
                done <= 1'b1;
            end
        end
    end
endmodule