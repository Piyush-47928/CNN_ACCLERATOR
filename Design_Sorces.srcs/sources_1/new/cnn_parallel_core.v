`timescale 1ns / 1ps

module cnn_parallel_core(

    input wire clk,
    input wire reset,
    input wire start,

    input wire [127:0] activation,
    input wire [127:0] weight,

    output reg [511:0] accumulator_output,
    output reg [127:0] output_int8,

    output wire busy,
    output wire done

);

    // Controller signals

    wire load_enable;
    wire compute_enable;
    wire accumulate_enable;
    wire requantize_enable;
    wire output_write_enable;


    // Datapath signals

    wire [511:0] mac_result;

    reg [511:0] accumulator;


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
    // PARALLEL MAC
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
    // OUTPUT
    // ------------------------------------------------

    always @(posedge clk) begin

        if (reset) begin

            accumulator_output <= 512'd0;
            output_int8 <= 128'd0;

        end

        else if (output_write_enable) begin

            accumulator_output <= accumulator;

            output_int8[7:0]     <= accumulator[7:0];
            output_int8[15:8]    <= accumulator[39:32];
            output_int8[23:16]   <= accumulator[71:64];
            output_int8[31:24]   <= accumulator[103:96];
            output_int8[39:32]   <= accumulator[135:128];
            output_int8[47:40]   <= accumulator[167:160];
            output_int8[55:48]   <= accumulator[199:192];
            output_int8[63:56]   <= accumulator[231:224];
            output_int8[71:64]   <= accumulator[263:256];
            output_int8[79:72]   <= accumulator[295:288];
            output_int8[87:80]   <= accumulator[327:320];
            output_int8[95:88]   <= accumulator[359:352];
            output_int8[103:96]  <= accumulator[391:384];
            output_int8[111:104] <= accumulator[423:416];
            output_int8[119:112] <= accumulator[455:448];
            output_int8[127:120] <= accumulator[487:480];

        end

    end

endmodule