`timescale 1ns / 1ps

module cnn_accelerator (
    input  wire         clk,
    input  wire         reset,
    input  wire         start,
    input  wire         load_done,
    input  wire         compute_done,
    input  wire         clear_acc,
    input  wire [127:0] activation,
    input  wire [127:0] weight,
    output wire [31:0]  result,
    output wire         load_en,
    output wire         compute_en,
    output wire         busy,
    output wire         done
);
    wire [511:0] accumulator_bus;
    controller CTRL (
        .clk         (clk),
        .reset       (reset),
        .start       (start),
        .load_done   (load_done),
        .compute_done(compute_done),
        .load_en     (load_en),
        .compute_en  (compute_en),
        .busy        (busy),
        .done        (done)
    );
    pe_array_16 PE_ARRAY (
        .clk         (clk),
        .reset       (reset),
        .enable       (compute_en),
        .clear_acc    (clear_acc),
        .activation   (activation),
        .weight       (weight),
        .accumulator  (accumulator_bus)
    );
    assign result = accumulator_bus[31:0];

endmodule