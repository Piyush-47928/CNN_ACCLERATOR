`timescale 1ns / 1ps

module address_counter(
    input wire clk,
    input wire reset,
    input wire enable,
    input wire clear,
    output reg [3:0] address
);
    always @(posedge clk) begin
        if (reset)
            address <= 4'd0;
        else if (clear)
            address <= 4'd0;
        else if (enable)
            address <= address + 4'd1;
    end
endmodule