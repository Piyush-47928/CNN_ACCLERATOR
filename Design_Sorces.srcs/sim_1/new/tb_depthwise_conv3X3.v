`timescale 1ns / 1ps

module tb_depthwise_conv3x3;

    reg clk;
    reg reset;
    reg start;

    reg [71:0] activation_data;
    reg [71:0] weight_data;

    wire signed [31:0] result;
    wire done;

    integer i;
    integer pass_count;
    integer fail_count;

    depthwise_conv3x3 DUT (
        .clk             (clk),
        .reset           (reset),
        .start           (start),
        .activation_data (activation_data),
        .weight_data     (weight_data),
        .result          (result),
        .done            (done)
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
        activation_data = 72'd0;
        weight_data     = 72'd0;

        pass_count = 0;
        fail_count = 0;

        $display("========================================");
        $display("DEPTHWISE CONVOLUTION TEST STARTED");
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

        // Test 2: Nine activations of 2, weights of 3.
        // Expected = 9 * (2 * 3) = 54.
        for (i = 0; i < 9; i = i + 1) begin
            activation_data[i*8 +: 8] = 8'sd2;
            weight_data[i*8 +: 8]     = 8'sd3;
        end

        start = 1'b1;

        @(posedge clk);
        #1;
        check_result(32'sd54, "Positive convolution");

        @(negedge clk);
        start = 1'b0;

        // Test 3: Nine activations of -3, weights of 5.
        // Expected = 9 * (-3 * 5) = -135.
        for (i = 0; i < 9; i = i + 1) begin
            activation_data[i*8 +: 8] = -8'sd3;
            weight_data[i*8 +: 8]     = 8'sd5;
        end

        start = 1'b1;

        @(posedge clk);
        #1;
        check_result(-32'sd135, "Negative convolution");

        @(negedge clk);
        start = 1'b0;

        // Test 4: Five +1 and four -1 activations.
        // All weights are 2.
        // Expected = (5 - 4) * 2 = 2.
        for (i = 0; i < 9; i = i + 1) begin
            if ((i % 2) == 0)
                activation_data[i*8 +: 8] = 8'sd1;
            else
                activation_data[i*8 +: 8] = -8'sd1;

            weight_data[i*8 +: 8] = 8'sd2;
        end

        start = 1'b1;

        @(posedge clk);
        #1;
        check_result(32'sd2, "Mixed signed convolution");

        @(negedge clk);
        start = 1'b0;

        // Test 5: Zero activations.
        activation_data = 72'd0;

        for (i = 0; i < 9; i = i + 1)
            weight_data[i*8 +: 8] = 8'sd7;

        start = 1'b1;

        @(posedge clk);
        #1;
        check_result(32'sd0, "Zero activation");

        @(negedge clk);
        start = 1'b0;

        // Test 6: done must return low after start is deasserted.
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
        $display("DEPTHWISE CONVOLUTION TEST REPORT");
        $display("PASS COUNT = %0d", pass_count);
        $display("FAIL COUNT = %0d", fail_count);

        if ((pass_count == 6) && (fail_count == 0))
            $display("DEPTHWISE VERIFICATION: PASS");
        else
            $display("DEPTHWISE VERIFICATION: FAIL");

        $display("========================================");

        $finish;
    end

endmodule