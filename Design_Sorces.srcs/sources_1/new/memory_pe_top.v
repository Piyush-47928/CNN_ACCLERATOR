`timescale 1ns / 1ps

module memory_pe_top #(
    parameter ADDR_WIDTH = 4
)(
    input wire clk,
    input wire reset,
    input wire start,
    input wire clear_acc,
    input wire activation_write_en,
    input wire [ADDR_WIDTH-1:0] activation_write_addr,
    input wire [127:0] activation_write_data,
    input wire weight_write_en,
    input wire [ADDR_WIDTH-1:0] weight_write_addr,
    input wire [127:0] weight_write_data,
    input wire [ADDR_WIDTH-1:0] activation_read_addr,
    input wire [ADDR_WIDTH-1:0] weight_read_addr,
    output wire [511:0] accumulator,
    output reg done,
    output reg busy
);
    localparam IDLE    = 2'd0;
    localparam READ    = 2'd1;
    localparam COMPUTE = 2'd2;
    localparam DONE    = 2'd3;
    reg [1:0] state;
    wire [127:0] activation_read_data;
    wire [127:0] weight_read_data;
    wire activation_read_valid;
    wire weight_read_valid;
    reg activation_read_en;
    reg weight_read_en;
    reg compute_en;
    activation_buffer_128 #(
        .ADDR_WIDTH(ADDR_WIDTH)
    ) ACTIVATION_MEMORY (
        .clk(clk),
        .reset(reset),
        .write_en(activation_write_en),
        .write_addr(activation_write_addr),
        .write_data(activation_write_data),
        .read_en(activation_read_en),
        .read_addr(activation_read_addr),
        .read_data(activation_read_data),
        .read_valid(activation_read_valid)
    );
    weight_buffer_128 #(
        .ADDR_WIDTH(ADDR_WIDTH)
    ) WEIGHT_MEMORY (
        .clk(clk),
        .reset(reset),
        .write_en(weight_write_en),
        .write_addr(weight_write_addr),
        .write_data(weight_write_data),
        .read_en(weight_read_en),
        .read_addr(weight_read_addr),
        .read_data(weight_read_data),
        .read_valid(weight_read_valid)
    );
    pe_array_16 PE_ARRAY (
        .clk(clk),
        .reset(reset),
        .enable(compute_en),
        .clear_acc(clear_acc),
        .activation(activation_read_data),
        .weight(weight_read_data),
        .accumulator(accumulator)
    );
    always @(*) begin
        activation_read_en = 1'b0;
        weight_read_en     = 1'b0;
        compute_en         = 1'b0;
        busy               = 1'b0;
        done               = 1'b0;
        case (state)
            IDLE: begin
            end
            READ: begin
                activation_read_en = 1'b1;
                weight_read_en     = 1'b1;
                busy               = 1'b1;
            end
            COMPUTE: begin
                compute_en = 1'b1;
                busy       = 1'b1;
            end
            DONE: begin
                done = 1'b1;
            end
            default: begin
            end
        endcase
    end
    always @(posedge clk) begin
        if (reset) begin
            state <= IDLE;
        end
        else begin
            case (state)
                IDLE: begin
                    if (start)
                        state <= READ;
                end
                READ: begin
                    state <= COMPUTE;
                end
                COMPUTE: begin
                    state <= DONE;
                end
                DONE: begin
                    state <= IDLE;
                end
                default: begin
                    state <= IDLE;
                end
            endcase
        end
    end
endmodule