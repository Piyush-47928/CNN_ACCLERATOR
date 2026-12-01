`timescale 1ns / 1ps

module conv3x3_engine(
    input wire clk,
    input wire reset,
    input wire enable,
    input wire signed [71:0] input_data,
    input wire signed [71:0] weight_data,
    input wire signed [31:0] bias,
    output reg signed [31:0] output_data,
    output reg done
);
    integer i;
    reg signed [7:0] input_value;
    reg signed [7:0] weight_value;
    reg signed [15:0] product;
    reg signed [31:0] sum;
    always @(posedge clk) begin
        if (reset) begin
            output_data <= 32'sd0;
            done <= 1'b0;
        end
        else begin
            done <= 1'b0;
            if (enable) begin
                sum = bias;
                for (i = 0; i < 9; i = i + 1) begin
                    input_value = input_data[i*8 +: 8];
                    weight_value = weight_data[i*8 +: 8];
                    product = input_value * weight_value;
                    sum = sum + product;
                end
                output_data <= sum;
                done <= 1'b1;
            end
        end
    end
endmodule