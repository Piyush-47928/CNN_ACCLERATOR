`timescale 1ns / 1ps

module cnn_int8_core(

    input wire clk,
    input wire reset,
    input wire start,

    input wire [127:0] activation,
    input wire [127:0] weight,

    input wire [511:0] bias,

    input wire signed [31:0] multiplier,
    input wire [5:0] shift,

    output reg [511:0] accumulator_output,
    output reg [127:0] output_int8,

    output wire busy,
    output wire done

);

    // ------------------------------------------------
    // CONTROLLER SIGNALS
    // ------------------------------------------------

    wire load_enable;
    wire compute_enable;
    wire accumulate_enable;
    wire requantize_enable;
    wire output_write_enable;


    // ------------------------------------------------
    // MAC ARRAY
    // ------------------------------------------------

    wire [511:0] mac_result;

    reg [511:0] accumulator;


    // ------------------------------------------------
    // REQUANTIZATION
    // ------------------------------------------------

    wire [127:0] requantized_output;


    // ------------------------------------------------
    // CONTROLLER
    // ------------------------------------------------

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


    // ------------------------------------------------
    // 16-PARALLEL MAC
    // ------------------------------------------------

    parllel_mac MAC_ARRAY (

        .weight(weight),
        .activation(activation),
        .acc(accumulator),
        .out(mac_result)

    );


    // ------------------------------------------------
    // ACCUMULATOR
    // ------------------------------------------------

    always @(posedge clk) begin

        if (reset) begin

            accumulator <= 512'd0;

        end

        else if (accumulate_enable) begin

            accumulator <= mac_result;

        end

    end


    // ------------------------------------------------
    // 16-LANE REQUANTIZER
    // ------------------------------------------------

    requantizer_array16 REQUANTIZER_ARRAY (

        .accumulator(accumulator),
        .bias(bias),

        .multiplier(multiplier),
        .shift(shift),

        .output_int8(requantized_output)

    );


    // ------------------------------------------------
    // OUTPUT REGISTER
    // ------------------------------------------------

    always @(posedge clk) begin

        if (reset) begin

            accumulator_output <= 512'd0;
            output_int8 <= 128'd0;

        end

        else if (requantize_enable) begin

            accumulator_output <= accumulator;
            output_int8 <= requantized_output;

        end

    end

endmodule