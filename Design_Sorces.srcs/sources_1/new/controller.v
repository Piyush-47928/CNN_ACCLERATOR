`timescale 1ns / 1ps

module controller (
    input  wire clk,
    input  wire reset,
    input  wire start,
    input  wire load_done,
    input  wire compute_done,
    output reg  load_en,
    output reg  compute_en,
    output reg  busy,
    output reg  done
);
    localparam IDLE    = 2'b00;
    localparam LOAD    = 2'b01;
    localparam COMPUTE = 2'b10;
    localparam DONE    = 2'b11;
    reg [1:0] state;
    reg [1:0] next_state;
    always @(posedge clk) begin
        if (reset)
            state <= IDLE;
        else
            state <= next_state;
    end
   always @(*) begin
        next_state = state;
        case (state)
            IDLE: begin
                if (start)
                    next_state = LOAD;
            end
            LOAD: begin
                if (load_done)
                    next_state = COMPUTE;
            end
            COMPUTE: begin
                if (compute_done)
                    next_state = DONE;
            end
            DONE: begin
                next_state = IDLE;
            end
            default: begin
                next_state = IDLE;
            end
        endcase
    end
    always @(*) begin
        load_en    = 1'b0;
        compute_en = 1'b0;
        busy       = 1'b0;
        done       = 1'b0;
        case (state)
            IDLE: begin
                busy = 1'b0;
            end
            LOAD: begin
                load_en = 1'b1;
                busy    = 1'b1;
            end
            COMPUTE: begin
                compute_en = 1'b1;
                busy       = 1'b1;
            end
            DONE: begin
                done = 1'b1;
            end
            default: begin
                busy = 1'b0;
            end
        endcase
    end
endmodule