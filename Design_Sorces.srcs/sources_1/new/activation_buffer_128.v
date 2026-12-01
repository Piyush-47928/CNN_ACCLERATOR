`timescale 1ns / 1ps

module activation_buffer_128 #(
    parameter ADDR_WIDTH = 4
)(
    input wire clk,
    input wire reset,
    input wire write_en,
    input wire [ADDR_WIDTH-1:0] write_addr,
    input wire [127:0] write_data,
    input wire read_en,
    input wire [ADDR_WIDTH-1:0] read_addr,
    output reg [127:0] read_data,
    output reg read_valid
);
    localparam DEPTH = (1 << ADDR_WIDTH);
    reg [127:0] memory [0:DEPTH-1];
    always @(posedge clk) begin
        if (reset) begin
            read_data  <= 128'b0;
            read_valid <= 1'b0;
        end
        else begin
            read_valid <= 1'b0;
            if (write_en)
                memory[write_addr] <= write_data;
            if (read_en) begin
                read_data  <= memory[read_addr];
                read_valid <= 1'b1;
            end
        end
    end
endmodule