`timescale 1ns / 1ps

module conv3x3_multi_channel_engine(
    input wire clk,
    input wire reset,
    input wire enable,
    input wire signed [71:0] input0_data,
    input wire signed [71:0] input1_data,
    input wire signed [71:0] weight0_data,
    input wire signed [71:0] weight1_data,
    input wire signed [31:0] bias,
    output reg signed [31:0] output_data,
    output reg done
);
    integer i;
    reg signed [7:0] input0_value;
    reg signed [7:0] input1_value;
    reg signed [7:0] weight0_value;
    reg signed [7:0] weight1_value;
    reg signed [15:0] product0;
    reg signed [15:0] product1;
    reg signed [31:0] sum0;
    reg signed [31:0] sum1;
    reg signed [31:0] total_sum;
    always @(posedge clk) begin
        if (reset) begin
            output_data <= 32'sd0;
            done <= 1'b0;
        end
        else begin
            done <= 1'b0;
            if (enable) begin
                sum0 = 32'sd0;
                sum1 = 32'sd0;
                for (i = 0; i < 9; i = i + 1) begin
                    input0_value = input0_data[i*8 +: 8];
                    weight0_value = weight0_data[i*8 +: 8];
                    product0 = input0_value * weight0_value;
                    sum0 = sum0 + product0;
                end
                for (i = 0; i < 9; i = i + 1) begin
                    input1_value = input1_data[i*8 +: 8];
                    weight1_value = weight1_data[i*8 +: 8];
                    product1 = input1_value * weight1_value;
                    sum1 = sum1 + product1;
                end
                total_sum = sum0 + sum1;
                output_data <= total_sum + bias;
                done <= 1'b1;
            end
        end
    end
endmodule