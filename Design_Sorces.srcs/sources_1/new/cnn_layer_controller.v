`timescale 1ns / 1ps

module cnn_layer_controller(
    input wire clk,
    input wire reset,
    input wire start,
    output reg conv1_enable,
    output reg relu1_enable,
    output reg pool1_enable,
    output reg dw_conv2_enable,
    output reg pw_conv2_enable,
    output reg relu2_enable,
    output reg pool2_enable,
    output reg dw_conv3_enable,
    output reg pw_conv3_enable,
    output reg relu3_enable,
    output reg dw_conv4_enable,
    output reg pw_conv4_enable,
    output reg relu4_enable,
    output reg gap_enable,
    output reg fc_enable,
    output reg busy,
    output reg done
);
    localparam IDLE       = 5'd0;
    localparam CONV1      = 5'd1;
    localparam RELU1      = 5'd2;
    localparam POOL1      = 5'd3;
    localparam DW_CONV2   = 5'd4;
    localparam PW_CONV2   = 5'd5;
    localparam RELU2      = 5'd6;
    localparam POOL2      = 5'd7;
    localparam DW_CONV3   = 5'd8;
    localparam PW_CONV3   = 5'd9;
    localparam RELU3      = 5'd10;
    localparam DW_CONV4   = 5'd11;
    localparam PW_CONV4   = 5'd12;
    localparam RELU4      = 5'd13;
    localparam GAP        = 5'd14;
    localparam FC         = 5'd15;
    localparam DONE_STATE = 5'd16;
    reg [4:0] state;
    reg [4:0] next_state;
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
                    next_state = CONV1;
            end
            CONV1:
                next_state = RELU1;
            RELU1:
                next_state = POOL1;
            POOL1:
                next_state = DW_CONV2;
            DW_CONV2:
                next_state = PW_CONV2;
            PW_CONV2:
                next_state = RELU2;
            RELU2:
                next_state = POOL2;
            POOL2:
                next_state = DW_CONV3;
            DW_CONV3:
                next_state = PW_CONV3;
            PW_CONV3:
                next_state = RELU3;
            RELU3:
                next_state = DW_CONV4;
            DW_CONV4:
                next_state = PW_CONV4;
            PW_CONV4:
                next_state = RELU4;
            RELU4:
                next_state = GAP;
            GAP:
                next_state = FC;
            FC:
                next_state = DONE_STATE;
            DONE_STATE:
                next_state = IDLE;
            default:
                next_state = IDLE;
        endcase
    end
    always @(*) begin
        conv1_enable     = 1'b0;
        relu1_enable     = 1'b0;
        pool1_enable     = 1'b0;
        dw_conv2_enable  = 1'b0;
        pw_conv2_enable  = 1'b0;
        relu2_enable     = 1'b0;
        pool2_enable     = 1'b0;
        dw_conv3_enable  = 1'b0;
        pw_conv3_enable  = 1'b0;
        relu3_enable     = 1'b0;
        dw_conv4_enable  = 1'b0;
        pw_conv4_enable  = 1'b0;
        relu4_enable     = 1'b0;
        gap_enable       = 1'b0;
        fc_enable        = 1'b0;
        busy             = 1'b0;
        done             = 1'b0;
        case (state)
            CONV1: begin
                conv1_enable = 1'b1;
                busy = 1'b1;
            end
            RELU1: begin
                relu1_enable = 1'b1;
                busy = 1'b1;
            end
            POOL1: begin
                pool1_enable = 1'b1;
                busy = 1'b1;
            end
            DW_CONV2: begin
                dw_conv2_enable = 1'b1;
                busy = 1'b1;
            end
            PW_CONV2: begin
                pw_conv2_enable = 1'b1;
                busy = 1'b1;
            end
            RELU2: begin
                relu2_enable = 1'b1;
                busy = 1'b1;
            end
            POOL2: begin
                pool2_enable = 1'b1;
                busy = 1'b1;
            end
            DW_CONV3: begin
                dw_conv3_enable = 1'b1;
                busy = 1'b1;
            end
            PW_CONV3: begin
                pw_conv3_enable = 1'b1;
                busy = 1'b1;
            end
            RELU3: begin
                relu3_enable = 1'b1;
                busy = 1'b1;
            end
            DW_CONV4: begin
                dw_conv4_enable = 1'b1;
                busy = 1'b1;
            end
            PW_CONV4: begin
                pw_conv4_enable = 1'b1;
                busy = 1'b1;
            end
            RELU4: begin
                relu4_enable = 1'b1;
                busy = 1'b1;
            end
            GAP: begin
                gap_enable = 1'b1;
                busy = 1'b1;
            end
            FC: begin
                fc_enable = 1'b1;
                busy = 1'b1;
            end
            DONE_STATE: begin
                done = 1'b1;
                busy = 1'b0;
            end
            default: begin
                busy = 1'b0;
            end
        endcase
    end
endmodule