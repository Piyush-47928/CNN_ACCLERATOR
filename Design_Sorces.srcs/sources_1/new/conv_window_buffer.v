`timescale 1ns / 1ps

module conv_window_buffer (
    input wire clk,
    input wire reset,
    input wire load_en,
    input wire [71:0] window_in,
    output reg [71:0] window_out,
    output reg valid
);
    always @(posedge clk) begin
        if (reset) begin
            window_out <= 72'b0;
            valid      <= 1'b0;
        end
        else begin
            if (load_en) begin
                window_out <= window_in;
                valid      <= 1'b1;
            end
        end
    end
endmodule