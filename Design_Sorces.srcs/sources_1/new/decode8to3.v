`timescale 1ns / 1ps

module decode8to3(
    input A,
    input B,
    input wire ENN,
    input wire [3:1]w,
    output [7:0] Y
    );
        
    not (w1, A);
    not (w2, B);
    not (w3, C);

    and (Y[0], ENN, w1, w2, w3);
    and (Y[1], ENN, w1, w2, C);
    and (Y[2], ENN, w1, B, w3);
    and (Y[3], ENN, w1, B, C);
    and (Y[4], ENN, A, w2, w3);
    and (Y[5], ENN, A, w2, C);
    and (Y[6], ENN, A, B, w3);
    and (Y[7], ENN, A, B, C);

endmodule
    