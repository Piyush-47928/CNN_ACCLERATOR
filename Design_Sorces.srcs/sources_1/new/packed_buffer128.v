`timescale 1ns / 1ps

module packed_buffer128(
    input wire clk,
    input wire reset,
    input wire write_enable,
    input wire [3:0] write_address,
    input wire [127:0] write_data,
    input wire [3:0] read_address,
    output wire [127:0] read_data
);
    reg [127:0] memory [0:15];
    integer i;
    always @(posedge clk) begin
        if (reset) begin
            for (i = 0; i < 16; i = i + 1)
                memory[i] <= 128'd0;
        end
        else if (write_enable) begin
            memory[write_address] <= write_data;
        end
    end
    assign read_data = memory[read_address];
endmodule