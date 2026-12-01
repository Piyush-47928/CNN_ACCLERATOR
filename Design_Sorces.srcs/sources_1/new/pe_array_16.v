`timescale 1ns / 1ps

module pe_array_16 (
    input  wire         clk,
    input  wire         reset,
    input  wire         enable,
    input  wire         clear_acc,

    input  wire [127:0] activation,
    input  wire [127:0] weight,

    output wire [511:0] accumulator
);

    genvar i;

    generate
        for (i = 0; i < 16; i = i + 1) begin : PE_LANES

            pe PE_INSTANCE (
                .clk         (clk),
                .reset       (reset),
                .enable      (enable),
                .clear_acc   (clear_acc),

                .activation  (activation[i*8 +: 8]),
                .weight      (weight[i*8 +: 8]),

                .accumulator (accumulator[i*32 +: 32])
            );

        end
    endgenerate

endmodule