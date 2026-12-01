`timescale 1ns / 1ps

module relu_engine(
    input wire signed [7:0] input_data,
    output wire signed [7:0] output_data
);
    assign output_data = (input_data < 0) ? 8'sd0 : input_data;
endmodule