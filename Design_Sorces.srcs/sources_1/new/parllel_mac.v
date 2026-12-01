`timescale 1ns /1ps

module parllel_mac(
    input wire [127:0] weight,
    input wire [127:0] activation,
    input wire [511:0] acc,
    output wire [511:0] out
    );
    wire signed [7:0]  A [15:0];
    wire signed [7:0]  B [15:0];
    wire signed [31:0] ACC [15:0];
    wire signed [31:0] OUT [15:0];
    assign A[0]   = activation[7:0];
    assign B[0]   = weight[7:0];
    assign ACC[0] = acc[31:0];
    genvar i;
    generate
        for (i = 1; i < 16; i = i + 1) begin : SUM
            assign A[i]   = activation[i*8 +: 8];
            assign B[i]   = weight[i*8 +: 8];
            assign ACC[i] = acc[i*32 +: 32];
        end
    endgenerate
    genvar j;
    generate
        for (j = 0; j < 16; j = j + 1) begin : MAC_ADD

            int8_mac MAC(
                .A(A[j]),
                .B(B[j]),
                .ACC(ACC[j]),
                .OUT(OUT[j])
            );
            assign out[(32*j)+31 : (32*j)] = OUT[j];
        end
    endgenerate
endmodule