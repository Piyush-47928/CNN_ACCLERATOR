`timescale 1ns / 1ps

module multi_word_memory_core(
    input wire clk,
    input wire reset,
    input wire start,

    output wire [127:0] output_int8,
    output wire busy,
    output wire done
);
    wire load_enable;
    wire compute_enable;
    wire accumulate_enable;
    wire address_enable;
    wire requantize_enable;
    wire output_write_enable;
    wire [1:0] word_address;
    wire [127:0] activation_word;
    wire [127:0] weight_word;
    reg [127:0] activation_memory [0:3];
    reg [127:0] weight_memory [0:3];
    assign activation_word = activation_memory[word_address];
    assign weight_word     = weight_memory[word_address];
    wire [511:0] mac_result;
    reg [511:0] accumulator;
    wire [127:0] requantized_output;
    multi_word_controller CONTROL (
        .clk(clk),
        .reset(reset),
        .start(start),
        .load_enable(load_enable),
        .compute_enable(compute_enable),
        .accumulate_enable(accumulate_enable),
        .address_enable(address_enable),
        .requantize_enable(requantize_enable),
        .output_write_enable(output_write_enable),
        .busy(busy),
        .done(done),
        .word_address(word_address)
    );
    parllel_mac MAC_ARRAY (
        .weight(weight_word),
        .activation(activation_word),
        .acc(512'd0),
        .out(mac_result)
    );
    always @(posedge clk) begin
        if (reset) begin
            accumulator <= 512'd0;
        end
        else if (accumulate_enable) begin
            accumulator <= accumulator + mac_result;
        end
    end
    requantizer_array16 REQUANTIZER (
        .accumulator(accumulator),
        .bias(512'd0),
        .multiplier(32'sd1),
        .shift(6'd0),
        .output_int8(requantized_output)
    );
    reg [127:0] output_register;
    always @(posedge clk) begin
        if (reset) begin
            output_register <= 128'd0;
        end
        else if (output_write_enable) begin
            output_register <= requantized_output;
        end
    end
    assign output_int8 = output_register;
endmodule