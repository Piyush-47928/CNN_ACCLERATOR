`timescale 1ns / 1ps

module pe (
    input  wire               clk,
    input  wire               reset,
    input  wire               enable,
    input  wire               clear_acc,

    input  wire signed [7:0]  activation,
    input  wire signed [7:0]  weight,

    output reg  signed [31:0] accumulator
);

    wire signed [15:0] product;
    wire signed [31:0] product_ext;

    assign product = activation * weight;

    assign product_ext = {
        {16{product[15]}},
        product
    };

    always @(posedge clk) begin
        if (reset)
            accumulator <= 32'sd0;
        else if (clear_acc)
            accumulator <= 32'sd0;
        else if (enable)
            accumulator <= accumulator + product_ext;
    end

endmodule