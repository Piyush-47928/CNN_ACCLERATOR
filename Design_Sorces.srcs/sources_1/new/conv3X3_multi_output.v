`timescale 1ns / 1ps

module conv3X3_multi_output(
    input  wire signed [71:0] input_channel0,
    input  wire signed [71:0] input_channel1,
    input  wire signed [71:0] weight00,
    input  wire signed [71:0] weight01,
    input  wire signed [71:0] weight10,
    input  wire signed [71:0] weight11,
    input  wire signed [31:0] bias0,
    input  wire signed [31:0] bias1,
    output wire signed [31:0] result0,
    output wire signed [31:0] result1
);
    wire signed [7:0] input0 [0:8];
    wire signed [7:0] input1 [0:8];
    wire signed [7:0] w00 [0:8];
    wire signed [7:0] w01 [0:8];
    wire signed [7:0] w10 [0:8];
    wire signed [7:0] w11 [0:8];
    wire signed [15:0] product00 [0:8];
    wire signed [15:0] product01 [0:8];
    wire signed [15:0] product10 [0:8];
    wire signed [15:0] product11 [0:8];
    wire signed [31:0] partial00;
    wire signed [31:0] partial01;
    wire signed [31:0] partial10;
    wire signed [31:0] partial11;
    genvar i;
    generate
        for (i = 0; i < 9; i = i + 1) begin : LANES
            assign input0[i] = input_channel0[i*8 +: 8];
            assign input1[i] = input_channel1[i*8 +: 8];
            assign w00[i] = weight00[i*8 +: 8];
            assign w01[i] = weight01[i*8 +: 8];
            assign w10[i] = weight10[i*8 +: 8];
            assign w11[i] = weight11[i*8 +: 8];
            assign product00[i] = input0[i] * w00[i];
            assign product01[i] = input1[i] * w01[i];
            assign product10[i] = input0[i] * w10[i];
            assign product11[i] = input1[i] * w11[i];
        end
    endgenerate
    assign partial00 =
          {{16{product00[0][15]}}, product00[0]}
        + {{16{product00[1][15]}}, product00[1]}
        + {{16{product00[2][15]}}, product00[2]}
        + {{16{product00[3][15]}}, product00[3]}
        + {{16{product00[4][15]}}, product00[4]}
        + {{16{product00[5][15]}}, product00[5]}
        + {{16{product00[6][15]}}, product00[6]}
        + {{16{product00[7][15]}}, product00[7]}
        + {{16{product00[8][15]}}, product00[8]};
    assign partial01 =
          {{16{product01[0][15]}}, product01[0]}
        + {{16{product01[1][15]}}, product01[1]}
        + {{16{product01[2][15]}}, product01[2]}
        + {{16{product01[3][15]}}, product01[3]}
        + {{16{product01[4][15]}}, product01[4]}
        + {{16{product01[5][15]}}, product01[5]}
        + {{16{product01[6][15]}}, product01[6]}
        + {{16{product01[7][15]}}, product01[7]}
        + {{16{product01[8][15]}}, product01[8]};
    assign partial10 =
          {{16{product10[0][15]}}, product10[0]}
        + {{16{product10[1][15]}}, product10[1]}
        + {{16{product10[2][15]}}, product10[2]}
        + {{16{product10[3][15]}}, product10[3]}
        + {{16{product10[4][15]}}, product10[4]}
        + {{16{product10[5][15]}}, product10[5]}
        + {{16{product10[6][15]}}, product10[6]}
        + {{16{product10[7][15]}}, product10[7]}
        + {{16{product10[8][15]}}, product10[8]};
    assign partial11 =
          {{16{product11[0][15]}}, product11[0]}
        + {{16{product11[1][15]}}, product11[1]}
        + {{16{product11[2][15]}}, product11[2]}
        + {{16{product11[3][15]}}, product11[3]}
        + {{16{product11[4][15]}}, product11[4]}
        + {{16{product11[5][15]}}, product11[5]}
        + {{16{product11[6][15]}}, product11[6]}
        + {{16{product11[7][15]}}, product11[7]}
        + {{16{product11[8][15]}}, product11[8]};
    assign result0 = partial00 + partial01 + bias0;
    assign result1 = partial10 + partial11 + bias1;
endmodule