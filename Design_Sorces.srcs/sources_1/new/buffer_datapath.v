`timescale 1ns / 1ps

module buffer_datapath(
    input  wire         clk,
    input  wire         reset,

    input  wire         load_enable,

    input  wire [3:0]   activation_address,
    input  wire [3:0]   weight_address,

    input  wire signed [7:0] activation_data,
    input  wire signed [7:0] weight_data,

    input  wire [3:0]   accumulator_read_address,
    input  wire [3:0]   accumulator_write_address,

    input  wire         accumulator_write_enable,

    input  wire [3:0]   output_write_address,
    input  wire         output_write_enable,

    input  wire [3:0]   output_read_address,

    output wire signed [31:0] accumulator_read_data,
    output wire signed [7:0]  output_read_data
);

    wire signed [7:0] activation_value;
    wire signed [7:0] weight_value;

    wire [127:0] activation_packed;
    wire [127:0] weight_packed;

    wire [511:0] accumulator_input;
    wire [511:0] accumulator_result;

    wire signed [7:0] output_data;

    /*
     * Activation Buffer
     */

    activation_buffer ACTIVATION_MEMORY (
        .clk(clk),
        .reset(reset),
        .write_enable(load_enable),
        .write_address(activation_address),
        .write_data(activation_data),
        .read_address(activation_address),
        .read_data(activation_value)
    );


    weight_buffer WEIGHT_MEMORY (
        .clk(clk),
        .reset(reset),
        .write_enable(load_enable),
        .write_address(weight_address),
        .write_data(weight_data),
        .read_address(weight_address),
        .read_data(weight_value)
    );


    genvar i;

    generate

        for (i = 0; i < 16; i = i + 1) begin : PACK_LANES

            assign activation_packed[i*8 +: 8] = activation_value;

            assign weight_packed[i*8 +: 8] = weight_value;

        end

    endgenerate


    assign accumulator_input = 512'd0;


    accelator_datapath DATAPATH (
        .activation(activation_packed),
        .weight(weight_packed),
        .acc(accumulator_input),
        .result(accumulator_result)
    );


    accumulator_buffer ACCUMULATOR_MEMORY (
        .clk(clk),
        .reset(reset),
        .write_enable(accumulator_write_enable),
        .write_address(accumulator_write_address),
        .write_data(accumulator_result[31:0]),
        .read_address(accumulator_read_address),
        .read_data(accumulator_read_data)
    );


    assign output_data = accumulator_result[7:0];


    output_buffer OUTPUT_MEMORY (
        .clk(clk),
        .reset(reset),
        .write_enable(output_write_enable),
        .write_address(output_write_address),
        .write_data(output_data),
        .read_address(output_read_address),
        .read_data(output_read_data)
    );

endmodule