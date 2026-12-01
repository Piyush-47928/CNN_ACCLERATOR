`timescale 1ns / 1ps

module maxpool2x2_engine(
    input wire signed [7:0] input0,
    input wire signed [7:0] input1,
    input wire signed [7:0] input2,
    input wire signed [7:0] input3,
    output wire signed [7:0] output_data
);
    wire signed [7:0] max01;
    wire signed [7:0] max23;
    assign max01 = (input0 > input1) ? input0 : input1;
    assign max23 = (input2 > input3) ? input2 : input3;
    assign output_data = (max01 > max23) ? max01 : max23;
endmodule