`timescale 1ns / 1ps

module multi_word_packed_core (
    input  wire         clk,
    input  wire         reset,
    input  wire         start,

    input  wire         activation_write_enable,
    input  wire [3:0]   activation_write_address,
    input  wire [127:0] activation_write_data,
    input  wire         weight_write_enable,
    input  wire [3:0]   weight_write_address,
    input  wire [127:0] weight_write_data,
    input  wire [511:0] bias,
    input  wire [4:0]   requant_shift,

    output wire [127:0] output_int8,
    output wire         busy,
    output wire         done
);

    wire load_enable;
    wire compute_enable;
    wire accumulate_enable;
    wire address_enable;
    wire requantize_enable;
    wire output_write_enable;
    wire [1:0] controller_word_address;
    wire [1:0] word_address;

    assign word_address = controller_word_address;

    wire [127:0] activation_word;
    wire [127:0] weight_word;
    wire [511:0] mac_result;
    reg [511:0] accumulator;
    wire [127:0] requantized_output;
    wire requantizer_done;
    reg [127:0] output_register;
    multi_word_controller CONTROL (
        .clk                 (clk),
        .reset               (reset),
        .start               (start),
        .load_enable         (load_enable),
        .compute_enable      (compute_enable),
        .accumulate_enable   (accumulate_enable),
        .address_enable      (address_enable),
        .requantize_enable   (requantize_enable),
        .output_write_enable (output_write_enable),
        .busy                (busy),
        .done                (done),
        .word_address        (controller_word_address)
    );

    packed_buffer128 ACTIVATION_BUFFER (
        .clk           (clk),
        .reset         (reset),

        .write_enable  (activation_write_enable && !busy),
        .write_address (activation_write_address),
        .write_data    (activation_write_data),

        .read_address  ({2'b00, word_address}),
        .read_data     (activation_word)
    );
    packed_buffer128 WEIGHT_BUFFER (
        .clk           (clk),
        .reset         (reset),
        .write_enable  (weight_write_enable && !busy),
        .write_address (weight_write_address),
        .write_data    (weight_write_data),
        .read_address  ({2'b00, word_address}),
        .read_data     (weight_word)
    );
    parllel_mac MAC_ARRAY (
        .weight     (weight_word),
        .activation (activation_word),
        .acc        (512'd0),
        .out        (mac_result)
    );
    always @(posedge clk) begin
        if (reset || (start && !busy && !done)) begin
            accumulator <= 512'd0;
        end
        else if (accumulate_enable) begin
            accumulator <= accumulator + mac_result;
        end
    end
    requantizer_array16 REQUANTIZER (
        .clk          (clk),
        .reset        (reset),
        .start        (requantize_enable),

        .accumulator  (accumulator),
        .bias         (bias),
        .shift        (requant_shift),

        .output_int8  (requantized_output),
        .done         (requantizer_done)
    );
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
