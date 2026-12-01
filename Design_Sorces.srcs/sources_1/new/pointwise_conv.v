`timescale 1ns / 1ps

module pointwise_conv(

    input wire signed [7:0] input_channel0,
    input wire signed [7:0] input_channel1,

    input wire signed [7:0] weight00,
    input wire signed [7:0] weight01,

    input wire signed [7:0] weight10,
    input wire signed [7:0] weight11,

    input wire signed [31:0] bias0,
    input wire signed [31:0] bias1,

    output wire signed [31:0] result0,
    output wire signed [31:0] result1

);
    wire signed [15:0] product00;
    wire signed [15:0] product01;
    wire signed [15:0] product10;
    wire signed [15:0] product11;
    assign product00 = input_channel0 * weight00;
    assign product01 = input_channel1 * weight01;
    assign product10 = input_channel0 * weight10;
    assign product11 = input_channel1 * weight11;
    assign result0 = bias0+ {{16{product00[15]}}, product00} + {{16{product01[15]}}, product01};
    assign result1 = bias1+ {{16{product10[15]}}, product10} + {{16{product11[15]}}, product11};
endmodule