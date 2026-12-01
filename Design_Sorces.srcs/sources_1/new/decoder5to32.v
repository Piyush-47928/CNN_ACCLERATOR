`timescale 1ns / 1ps

module decoder5to32(
    input wire [4:0] A,
    output wire [31:0] Y
);

    wire [3:0] EN;

    decoder2to4 D0 (.A(A[2]), .B(A[1]), .Y(EN[3:0]));
    
    decode8to3 D1 (.A(A[2]), .B(A[1]),.ENN(A[0]), .w(EN[0]), .Y(Y[7:0]));
    
    decode8to3 D2 (.A(A[2]), .B(A[1]),.ENN(A[0]), .w(EN[1]), .Y(Y[15:8]));
    
    decode8to3 D3 (.A(A[2]), .B(A[1]),.ENN(A[0]), .w(EN[2]), .Y(Y[23:16]));
    
    decode8to3 D4 (.A(A[2]), .B(A[1]),.ENN(A[0]), .w(EN[3]), .Y(Y[31:24]));

endmodule