`timescale 1ns / 1ps

module tb_conv3x3_multi_channel;

    reg clk;
    reg reset;
    reg start;

    reg [215:0] activation_data;
    reg [215:0] weight_data;

    wire signed [31:0] result;
    wire done;

    integer i;
    integer pass_count;
    integer fail_count;

    conv3x3_multi_channel DUT (
        .clk             (clk),
        .reset            (reset),
        .start             (start),
        .activation_data   (activation_data),
        .weight_data       (weight_data),
        .result            (result),
        .done              (done)
    );

    // 10 ns clock period.
    initial clk = 1'b0;
    always #5 clk = ~clk;

    task check_result;
        input signed [31:0] expected;
        input [8*40-1:0] test_name;

        begin
            if (result === expected && done === 1'b1) begin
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
        reset          = 1'b0;
        start          = 1'b0;
        activation_data = 216'd0;
        weight_data     = 216'd0;

        pass_count = 0;
        fail_count = 0;

        $display("========================================");
        $display("MULTI-CHANNEL CONVOLUTION TEST STARTED");
        $display("========================================");

        // Test 1: Reset.
        @(negedge clk);
        reset = 1'b1;

        @(posedge clk);
        #1;

        if (result === 32'sd0 && done === 1'b0) begin
            $display("PASS: Reset");
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: Reset");
            fail_count = fail_count + 1;
        end

        @(negedge clk);
        reset = 1'b0;

        // Test 2: 27 activations of 1, weights of 2.
        // Expected = 27 * (1 * 2) = 54.
        for (i = 0; i < 27; i = i + 1) begin
            activation_data[i*8 +: 8] = 8'sd1;
            weight_data[i*8 +: 8]     = 8'sd2;
        end

        start = 1'b1;

        @(posedge clk);
        #1;
        check_result(32'sd54, "Positive multi-channel sum");

        @(negedge clk);
        start = 1'b0;

        // Test 3: 27 activations of -3, weights of 5.
        // Expected = 27 * (-3 * 5) = -405.
        for (i = 0; i < 27; i = i + 1) begin
            activation_data[i*8 +: 8] = -8'sd3;
            weight_data[i*8 +: 8]     = 8'sd5;
        end

        start = 1'b1;

        @(posedge clk);
        #1;
        check_result(-32'sd405, "Negative multi-channel sum");

        @(negedge clk);
        start = 1'b0;

        // Test 4: Alternate +1 and -1 activations.
        // 14 positive terms and 13 negative terms,
        // each multiplied by 2.
        // Expected = (14 - 13) * 2 = 2.
        for (i = 0; i < 27; i = i + 1) begin
            if ((i % 2) == 0)
                activation_data[i*8 +: 8] = 8'sd1;
            else
                activation_data[i*8 +: 8] = -8'sd1;

            weight_data[i*8 +: 8] = 8'sd2;
        end

        start = 1'b1;

        @(posedge clk);
        #1;
        check_result(32'sd2, "Mixed signed multi-channel sum");

        @(negedge clk);
        start = 1'b0;

        // Test 5: done must return low after start is deasserted.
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
        $display("MULTI-CHANNEL TEST REPORT");
        $display("PASS COUNT = %0d", pass_count);
        $display("FAIL COUNT = %0d", fail_count);

        if (pass_count == 5 && fail_count == 0)
            $display("MULTI-CHANNEL VERIFICATION: PASS");
        else
            $display("MULTI-CHANNEL VERIFICATION: FAIL");

        $display("========================================");
        $finish;
    end

endmodule