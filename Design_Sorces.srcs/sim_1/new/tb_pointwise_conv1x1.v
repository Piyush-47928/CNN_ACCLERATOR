`timescale 1ns / 1ps

module tsb_pointwise_conv1x1;

    reg clk;
    reg reset;
    reg start;

    reg [23:0] activation_data;
    reg [23:0] weight_data;

    wire signed [31:0] result;
    wire done;

    integer pass_count;
    integer fail_count;

    pointwise_conv1x1 DUT (
        .clk             (clk),
        .reset           (reset),
        .start           (start),
        .activation_data (activation_data),
        .weight_data     (weight_data),
        .result          (result),
        .done             (done)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    task check_result;
        input signed [31:0] expected;
        input [8*40-1:0] test_name;

        begin
            if ((result === expected) && (done === 1'b1)) begin
                $display(
                    "PASS: %0s | Expected=%0d Actual=%0d",
                    test_name, expected, result
                );
                pass_count = pass_count + 1;
            end
            else begin
                $display(
                    "FAIL: %0s | Expected=%0d Actual=%0d Done=%b",
                    test_name, expected, result, done
                );
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        reset           = 1'b0;
        start           = 1'b0;
        activation_data = 24'd0;
        weight_data     = 24'd0;

        pass_count = 0;
        fail_count = 0;

        $display("========================================");
        $display("POINTWISE CONVOLUTION TEST STARTED");
        $display("========================================");

        // Test 1: Reset.
        @(negedge clk);
        reset = 1'b1;

        @(posedge clk);
        #1;

        if ((result === 32'sd0) && (done === 1'b0)) begin
            $display("PASS: Reset");
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: Reset");
            fail_count = fail_count + 1;
        end

        @(negedge clk);
        reset = 1'b0;

        // Test 2:
        // Activations [2, -3, 4]
        // Weights     [5,  2, -1]
        // Result = 10 - 6 - 4 = 0.
        activation_data[7:0]   = 8'sd2;
        activation_data[15:8]  = -8'sd3;
        activation_data[23:16] = 8'sd4;

        weight_data[7:0]   = 8'sd5;
        weight_data[15:8]  = 8'sd2;
        weight_data[23:16] = -8'sd1;

        start = 1'b1;

        @(posedge clk);
        #1;
        check_result(32'sd0, "Mixed signed values");

        @(negedge clk);
        start = 1'b0;

        // Test 3:
        // Activations [1, 2, 3]
        // Weights     [4, 5, 6]
        // Result = 4 + 10 + 18 = 32.
        activation_data[7:0]   = 8'sd1;
        activation_data[15:8]  = 8'sd2;
        activation_data[23:16] = 8'sd3;

        weight_data[7:0]   = 8'sd4;
        weight_data[15:8]  = 8'sd5;
        weight_data[23:16] = 8'sd6;

        start = 1'b1;

        @(posedge clk);
        #1;
        check_result(32'sd32, "Positive dot product");

        @(negedge clk);
        start = 1'b0;

        // Test 4:
        // Activations [-2, 3, -4]
        // Weights     [ 5,-2,  1]
        // Result = -10 - 6 - 4 = -20.
        activation_data[7:0]   = -8'sd2;
        activation_data[15:8]  = 8'sd3;
        activation_data[23:16] = -8'sd4;

        weight_data[7:0]   = 8'sd5;
        weight_data[15:8]  = -8'sd2;
        weight_data[23:16] = 8'sd1;

        start = 1'b1;

        @(posedge clk);
        #1;
        check_result(-32'sd20, "Negative dot product");

        @(negedge clk);
        start = 1'b0;

        // Test 5: Zero activations.
        activation_data = 24'd0;

        weight_data[7:0]   = 8'sd10;
        weight_data[15:8]  = -8'sd20;
        weight_data[23:16] = 8'sd30;

        start = 1'b1;

        @(posedge clk);
        #1;
        check_result(32'sd0, "Zero activations");

        @(negedge clk);
        start = 1'b0;

        // Test 6: done must return low.
        @(posedge clk);
        #1;

        if (done === 1'b0) begin
            $display("PASS: Done pulse deasserts");
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: Done pulse deasserts");
            fail_count = fail_count + 1;
        end

        $display("========================================");
        $display("POINTWISE CONVOLUTION TEST REPORT");
        $display("PASS COUNT = %0d", pass_count);
        $display("FAIL COUNT = %0d", fail_count);

        if ((pass_count == 6) && (fail_count == 0))
            $display("POINTWISE VERIFICATION: PASS");
        else
            $display("POINTWISE VERIFICATION: FAIL");

        $display("========================================");

        $finish;
    end

endmodule