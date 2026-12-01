`timescale 1ns / 1ps

module pointwise_conv1x1_multi (
    input  wire         clk,
    input  wire         reset,
    input  wire         start,

    input  wire [23:0]  activation_data,
    input  wire [95:0]  weight_data,

    output reg  [127:0] results,
    output reg          done
);

    // Calculate four independent output channels.
    function [127:0] calculate_all;
        input [23:0] activations;
        input [95:0] weights;

        integer o;
        integer k;

        reg signed [7:0]  activation_value;
        reg signed [7:0]  weight_value;
        reg signed [15:0] product;
        reg signed [31:0] sum;

        begin
            calculate_all = 128'd0;

            for (o = 0; o < 4; o = o + 1) begin
                sum = 32'sd0;

                for (k = 0; k < 3; k = k + 1) begin
                    activation_value =
                        activations[k*8 +: 8];

                    weight_value =
                        weights[(o*24) + (k*8) +: 8];

                    product = activation_value * weight_value;

                    // Sign-extend the INT16 product to INT32.
                    sum = sum + {
                        {16{product[15]}},
                        product
                    };
                end

                calculate_all[o*32 +: 32] = sum;
            end
        end
    endfunction

    // Synchronous active-high reset.
    always @(posedge clk) begin
        if (reset) begin
            results <= 128'd0;
            done    <= 1'b0;
        end
        else begin
            done <= 1'b0;

            if (start) begin
                results <= calculate_all(
                    activation_data,
                    weight_data
                );

                done <= 1'b1;
            end
        end
    end

endmodule