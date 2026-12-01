`timescale 1ns / 1ps

module requantizer_array16 (
    input  wire         clk,
    input  wire         reset,
    input  wire         start,
    input  wire [511:0] accumulator,
    input  wire [511:0] bias,
    input  wire [4:0]   shift,
    output wire [127:0] output_int8,
    output wire         done
);
    wire [15:0] lane_done;
    genvar i;
    generate
        for (i = 0; i < 16; i = i + 1) begin : REQUANTIZER_LANES
            wire signed [31:0] accumulator_lane;
            wire signed [31:0] bias_lane;
            wire signed [7:0]  output_lane;
            assign accumulator_lane = accumulator[i*32 +: 32];
            assign bias_lane        = bias[i*32 +: 32];
            requantizer REQUANTIZER_INSTANCE (
                .clk          (clk),
                .reset        (reset),
                .start        (start),
                .accumulator  (accumulator_lane),
                .bias          (bias_lane),
                .shift_amount (shift),
                .result        (output_lane),
                .done          (lane_done[i])
            );
            assign output_int8[i*8 +: 8] = output_lane;
        end
    endgenerate
    assign done = &lane_done;
endmodule