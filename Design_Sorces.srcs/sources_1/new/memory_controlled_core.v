`timescale 1ns / 1ps

module memory_controlled_core(
    input wire clk,
    input wire reset,
    input wire start,
    input wire [127:0] activation_input,
    input wire [127:0] weight_input,
    input wire [511:0] bias,
    input wire signed [31:0] multiplier,
    input wire [5:0] shift,
    output wire [127:0] output_data,
    output wire busy,
    output wire done
);
    wire load_enable;
    wire compute_enable;
    wire accumulate_enable;
    wire requantize_enable;
    wire output_write_enable;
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
    reg [3:0] activation_address;
    reg [3:0] weight_address;
    reg [3:0] output_address;
    always @(posedge clk) begin
        if (reset) begin
            activation_address <= 4'd0;
            weight_address <= 4'd0;
            output_address <= 4'd0;
        end
        else begin
            activation_address <= 4'd0;
            weight_address <= 4'd0;
            output_address <= 4'd0;
        end
    end
    wire [127:0] activation_from_memory;
    packed_buffer128 ACTIVATION_BUFFER (
        .clk(clk),
        .reset(reset),
        .write_enable(load_enable),
        .write_address(activation_address),
        .write_data(activation_input),
        .read_address(activation_address),
        .read_data(activation_from_memory)
    );
    wire [127:0] weight_from_memory;
    packed_buffer128 WEIGHT_BUFFER (
        .clk(clk),
        .reset(reset),
        .write_enable(load_enable),
        .write_address(weight_address),
        .write_data(weight_input),
        .read_address(weight_address),
        .read_data(weight_from_memory)
    );
    reg [511:0] accumulator;
    wire [511:0] mac_result;
    parllel_mac MAC_ARRAY (
        .weight(weight_from_memory),
        .activation(activation_from_memory),
        .acc(accumulator),
        .out(mac_result)
    );
    always @(posedge clk) begin
        if (reset)
            accumulator <= 512'd0;
        else if (accumulate_enable)
            accumulator <= mac_result;
    end
    wire [127:0] requantized_output;
    requantizer_array16 REQUANTIZER_ARRAY (
        .accumulator(accumulator),
        .bias(bias),
        .multiplier(multiplier),
        .shift(shift),
        .output_int8(requantized_output)
    );
    reg [127:0] output_register;
    always @(posedge clk) begin
        if (reset)
            output_register <= 128'd0;
        else if (output_write_enable)
            output_register <= requantized_output;
    end
    assign output_data = output_register;
endmodule