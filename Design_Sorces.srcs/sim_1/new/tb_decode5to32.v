`timescale 1ns / 1ps

module decoder5to32_tb;

    reg [4:0] A;
    wire [31:0] Y;

    decoder5to32 DUT (
        .A(A),
        .Y(Y)
    );

    initial begin

        A = 5'b00000; #10;

        A = 5'b00000; #10;
        
        A = 5'b00111; #10;

        A = 5'b01000; #10;

        A = 5'b01111; #10;

        A = 5'b10000; #10;

        A = 5'b10101; #10;

        A = 5'b11000; #10;

        A = 5'b11111; #10;

        $finish;

    end

endmodule