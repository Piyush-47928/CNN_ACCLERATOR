`timescale 1ns / 1ps

module conv3x3 (
    input  wire         clk,
    input  wire         reset,
    input  wire         start,

    input  wire [71:0]  activation_window,
    input  wire [71:0]  weight_kernel,

    output reg  signed [31:0] result,
    output reg          done
);

    // Nine signed INT8 products are accumulated into INT32.
    function signed [31:0] calculate_sum;
        input [71:0] activations;
        input [71:0] weights;

        integer k;

        reg signed [7:0]  activation_value;
        reg signed [7:0]  weight_value;
        reg signed [15:0] product;
        reg signed [31:0] sum;

        begin
            sum = 32'sd0;

            for (k = 0; k < 9; k = k + 1) begin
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

    // Capture the convolution result when start is asserted.
    always @(posedge clk) begin
        if (reset) begin
            result <= 32'sd0;
            done   <= 1'b0;
        end
        else begin
            done <= 1'b0;

            if (start) begin
                result <= calculate_sum(
                    activation_window,
                    weight_kernel
                );

                done <= 1'b1;
            end
        end
    end

endmodule