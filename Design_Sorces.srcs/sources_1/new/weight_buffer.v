`timescale 1ns/ 1ps

module weight_buffer(
    input  wire             clk,
    input  wire             reset,
    input  wire             write_enable,
    input  wire [3:0]       write_address,
    input  wire signed [7:0] write_data,

    input  wire [3:0]       read_address,
    output wire signed [7:0] read_data
);

    reg signed [7:0] memory [0:15];

    integer i;

    always @(posedge clk) begin

        if (reset) begin

            for (i = 0; i < 16; i = i + 1)
                memory[i] <= 8'sd0;

        end
        else if (write_enable) begin

            memory[write_address] <= write_data;

        end

    end

    assign read_data = memory[read_address];

endmodule