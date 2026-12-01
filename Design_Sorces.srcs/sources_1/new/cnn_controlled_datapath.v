`timescale 1ns / 1ps

module cnn_controlled_datapath(

    input wire clk,
    input wire reset,
    input wire start,

    input wire signed [7:0] activation_data,
    input wire signed [7:0] weight_data,

    output wire signed [7:0] output_data,

    output wire busy,
    output wire done

);

    /*
     * Controller signals
     */

    wire load_enable;
    wire compute_enable;
    wire accumulate_enable;
    wire requantize_enable;
    wire output_write_enable;


    /*
     * Controller
     */

    controller CONTROL (

        .clk(clk),
        .reset(reset),
        .start(start),

        .load_enable(load_enable),
        .compute_enable(compute_enable),
        .accumulate_enable(accumulate_enable),
        .requantize_enable(requantize_enable),
        .output_write_enable(output_write_enable),

        .busy(busy),
        .done(done)

    );


    /*
     * Temporary datapath for integration test.
     *
     * The actual memory/address controller will be
     * expanded later.
     */

    wire signed [31:0] mac_result;

    wire signed [15:0] product;

    assign product = activation_data * weight_data;

    assign mac_result = {{16{product[15]}}, product};


    /*
     * Temporary INT8 output.
     *
     * Requantization will replace this later.
     */

    assign output_data = mac_result[7:0];


endmodule