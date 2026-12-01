`timescale 1ns / 1ps

module multi_word_controller (
    input  wire       clk,
    input  wire       reset,
    input  wire       start,
    output reg        load_enable,
    output reg        compute_enable,
    output reg        accumulate_enable,
    output reg        address_enable,
    output reg        requantize_enable,
    output reg        output_write_enable,
    output reg        busy,
    output reg        done,
    output reg [1:0]  word_address
);
    localparam IDLE         = 3'd0;
    localparam LOAD         = 3'd1;
    localparam COMPUTE      = 3'd2;
    localparam ACCUMULATE   = 3'd3;
    localparam NEXT_ADDR    = 3'd4;
    localparam REQUANTIZE   = 3'd5;
    localparam WRITE_OUTPUT = 3'd6;
    localparam DONE         = 3'd7;
    reg [2:0] state;
    reg [2:0] next_state;
    always @(posedge clk) begin
        if (reset) begin
            state        <= IDLE;
            word_address <= 2'd0;
        end else begin
            state <= next_state;

            if (state == IDLE && start)
                word_address <= 2'd0;
            else if (state == NEXT_ADDR)
                word_address <= word_address + 1'b1;
        end
    end
    always @(*) begin
        next_state = state;
        case (state)
            IDLE: begin
                if (start)
                    next_state = LOAD;
                else
                    next_state = IDLE;
            end
            LOAD:
                next_state = COMPUTE;
            COMPUTE:
                next_state = ACCUMULATE;
            ACCUMULATE: begin
                if (word_address == 2'd3)
                    next_state = REQUANTIZE;
                else
                    next_state = NEXT_ADDR;
            end
            NEXT_ADDR:
                next_state = LOAD;
            REQUANTIZE:
                next_state = WRITE_OUTPUT;
            WRITE_OUTPUT:
                next_state = DONE;
            DONE:
                next_state = IDLE;
            default:
                next_state = IDLE;
        endcase
    end
    always @(*) begin
        load_enable        = 1'b0;
        compute_enable     = 1'b0;
        accumulate_enable  = 1'b0;
        address_enable     = 1'b0;
        requantize_enable  = 1'b0;
        output_write_enable = 1'b0;
        busy               = 1'b0;
        done               = 1'b0;
        case (state)
            IDLE: begin
                busy = 1'b0;
            end
            LOAD: begin
                load_enable    = 1'b1;
                busy           = 1'b1;
            end
            COMPUTE: begin
                compute_enable = 1'b1;
                busy           = 1'b1;
            end
            ACCUMULATE: begin
                accumulate_enable = 1'b1;
                busy              = 1'b1;
            end
            NEXT_ADDR: begin
                address_enable = 1'b1;
                busy           = 1'b1;
            end
            REQUANTIZE: begin
                requantize_enable = 1'b1;
                busy              = 1'b1;
            end
            WRITE_OUTPUT: begin
                output_write_enable = 1'b1;
                busy                = 1'b1;
            end
            DONE: begin
                done = 1'b1;
                busy = 1'b0;
            end
            default: begin
                busy = 1'b0;
                done = 1'b0;
            end
        endcase
    end
endmodule
