`timescale 1ns / 1ps

module tb_requantizer;

    reg clk;
    reg reset;
    reg start;

    reg signed [31:0] accumulator;
    reg signed [31:0] bias;
    reg [4:0] shift_amount;

    wire signed [7:0] result;
    wire done;

    integer pass_count;
    integer fail_count;

    requantizer DUT (
        .clk(clk),
        .reset(reset),
        .start(start),
        .accumulator(accumulator),
        .bias(bias),
        .shift_amount(shift_amount),
        .result(result),
        .done(done)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    task run_test;
        input signed [31:0] test_acc;
        input signed [31:0] test_bias;
        input [4:0] test_shift;
        input signed [7:0] expected;
        input [8*40-1:0] test_name;

        begin
            @(negedge clk);
            accumulator = test_acc;
            bias = test_bias;
            shift_amount = test_shift;
            start = 1'b1;

            @(posedge clk);
            #1;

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

            @(negedge clk);
            start = 1'b0;

            @(posedge clk);
            #1;

            if (done !== 1'b0) begin
                $display("FAIL: done pulse deassertion");
                fail_count = fail_count + 1;
            end
            else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    initial begin
        reset = 1'b0;
        start = 1'b0;
        accumulator = 0;
        bias = 0;
        shift_amount = 0;
        pass_count = 0;
        fail_count = 0;

        $display("========================================");
        $display("REQUANTIZER TEST STARTED");
        $display("========================================");

        @(negedge clk);
        reset = 1'b1;

        @(posedge clk);
        #1;

        if ((result === 8'sd0) && (done === 1'b0)) begin
            $display("PASS: Reset");
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: Reset");
            fail_count = fail_count + 1;
        end

        @(negedge clk);
        reset = 1'b0;

        run_test(100,   20, 2,  30, "Positive scaling");
        run_test(-100,   0, 2, -25, "Negative scaling");
        run_test(6,      0, 2,   2, "Positive tie rounding");
        run_test(-6,     0, 2,  -2, "Negative tie rounding");
        run_test(1000,   0, 0, 127, "Positive saturation");
        run_test(-1000,  0, 0,-128, "Negative saturation");
        run_test(0,      0, 0,   0, "Zero input");

        $display("========================================");
        $display("REQUANTIZER TEST REPORT");
        $display("PASS COUNT = %0d", pass_count);
        $display("FAIL COUNT = %0d", fail_count);

        if ((pass_count == 15) && (fail_count == 0))
            $display("REQUANTIZER VERIFICATION: PASS");
        else
            $display("REQUANTIZER VERIFICATION: FAIL");

        $display("========================================");
        $finish;
    end

endmodule