`timescale 1ns / 1ps

module pointwise_conv1x1 (
    input  wire         clk,
    input  wire         reset,
    input  wire         start,
    input  wire [23:0]  activation_data,
    input  wire [23:0]  weight_data,
    output reg signed [31:0] result,
    output reg          done
);
    function signed [31:0] calculate_sum;
        input [23:0] activations;
        input [23:0] weights;
        integer k;
        reg signed [7:0]  activation_value;
        reg signed [7:0]  weight_value;
        reg signed [15:0] product;
        reg signed [31:0] sum;
        begin
            sum = 32'sd0;
            for (k = 0; k < 3; k = k + 1) begin
                activation_value = activations[k*8 +: 8];
                weight_value     = weights[k*8 +: 8];
                product = activation_value * weight_value;
                sum = sum + {
                    {16{product[15]}},
                    product
                };
            end
            calculate_sum = sum;
        end
    endfunction
    always @(posedge clk) begin
        if (reset) begin
            result <= 32'sd0;
            done   <= 1'b0;
        end
        else begin
            done <= 1'b0;
            if (start) begin
                result <= calculate_sum(
                    activation_data,
                    weight_data
                );
                done <= 1'b1;
            end
        end
    end
endmodule