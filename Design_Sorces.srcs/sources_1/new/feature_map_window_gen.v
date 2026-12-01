`timescale 1ns / 1ps

module feature_map_window_gen #(
    parameter MAP_WIDTH  = 5,
    parameter MAP_HEIGHT = 5
)(
    input wire clk,
    input wire reset,
    input wire start,

    input wire [MAP_WIDTH*MAP_HEIGHT*8-1:0] feature_map,

    output reg [71:0] window_out,
    output reg valid,
    output reg done,
    output reg busy
);

    localparam OUT_WIDTH  = MAP_WIDTH  - 2;
    localparam OUT_HEIGHT = MAP_HEIGHT - 2;

    reg active;
    reg [15:0] row;
    reg [15:0] col;

    integer r;
    integer c;
    integer byte_index;

    always @(posedge clk) begin
        if (reset) begin
            active     <= 1'b0;
            row        <= 0;
            col        <= 0;
            window_out <= 72'b0;
            valid      <= 1'b0;
            done       <= 1'b0;
            busy       <= 1'b0;
        end
        else begin
            valid <= 1'b0;
            done  <= 1'b0;

            if (!active && start) begin
                row    <= 0;
                col    <= 0;
                active <= 1'b1;
                busy   <= 1'b1;
            end
            else if (active) begin
                // Assemble the current 3x3 window in row-major order.
                for (r = 0; r < 3; r = r + 1) begin
                    for (c = 0; c < 3; c = c + 1) begin
                        byte_index =
                            ((row + r) * MAP_WIDTH) + col + c;

                        window_out[(r*3+c)*8 +: 8] <=
                            feature_map[byte_index*8 +: 8];
                    end
                end

                valid <= 1'b1;

                if ((row == OUT_HEIGHT-1) &&
                    (col == OUT_WIDTH-1)) begin
                    active <= 1'b0;
                    busy   <= 1'b0;
                    done   <= 1'b1;
                end
                else if (col == OUT_WIDTH-1) begin
                    col <= 0;
                    row <= row + 1'b1;
                end
                else begin
                    col <= col + 1'b1;
                end
            end
            else begin
                busy <= 1'b0;
            end
        end
    end

endmodule