`timescale 1ns /1ps
module int8_mac(
    input wire signed [7:0] A,
    input wire signed [7:0] B,
    input wire signed [31:0] ACC,
    output wire signed [31:0] OUT 
    );
   
    wire signed [15:0] PRODUCT;
    
    assign PRODUCT = A*B;
    assign OUT = ACC +{{16{PRODUCT[15]}}, PRODUCT};
    
endmodule
