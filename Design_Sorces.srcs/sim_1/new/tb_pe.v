`timescale 1ns / 1ps

module tb_pe;

    reg clk;
    reg reset;
    reg enable;
    reg clear_acc;

    reg signed [7:0] activation;
    reg signed [7:0] weight;

    wire signed [31:0] accumulator;

    integer pass_count;
    integer fail_count;

    pe DUT (
        .clk(clk),
        .reset(reset),
        .enable(enable),
        .clear_acc(clear_acc),
        .activation(activation),
        .weight(weight),
        .accumulator(accumulator)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    task check_result;
        input signed [31:0] expected;
        input [8*40-1:0] test_name;
        begin
            if (accumulator === expected) begin
                $display(
                    "PASS: %0s | Expected=%0d Actual=%0d",
                    test_name, expected, accumulator
                );
                pass_count = pass_count + 1;
            end
            else begin
                $display(
                    "FAIL: %0s | Expected=%0d Actual=%0d",
                    test_name, expected, accumulator
                );
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        reset      = 1'b0;
        enable     = 1'b0;
        clear_acc  = 1'b0;
        activation = 8'sd0;
        weight     = 8'sd0;

        pass_count = 0;
        fail_count = 0;

        $display("================================");
        $display("PROCESSING ELEMENT TEST STARTED");
        $display("================================");

        // Test 1: Reset
        @(negedge clk);
        reset = 1'b1;

        @(posedge clk);
        #1;
        check_result(32'sd0, "Reset");

        @(negedge clk);
        reset = 1'b0;

        // Test 2: 5 * 3 = 15
        activation = 8'sd5;
        weight     = 8'sd3;
        enable     = 1'b1;

        @(posedge clk);
        #1;
        check_result(32'sd15, "Positive multiplication");

        // Test 3: 15 + (2 * 4) = 23
        @(negedge clk);
        activation = 8'sd2;
        weight     = 8'sd4;

        @(posedge clk);
        #1;
        check_result(32'sd23, "Accumulation");

        // Test 4: 23 + (-3 * 5) = 8
        @(negedge clk);
        activation = -8'sd3;
        weight     = 8'sd5;

        @(posedge clk);
        #1;
        check_result(32'sd8, "Negative multiplication");

        // Test 5: Disabled accumulator holds its value
        @(negedge clk);
        enable     = 1'b0;
        activation = 8'sd10;
        weight     = 8'sd10;

        @(posedge clk);
        #1;
        check_result(32'sd8, "Enable disabled");

        // Test 6: Clear accumulator
        @(negedge clk);
        clear_acc = 1'b1;

        @(posedge clk);
        #1;
        check_result(32'sd0, "Clear accumulator");

        @(negedge clk);
        clear_acc = 1'b0;

        $display("================================");
        $display("PROCESSING ELEMENT TEST REPORT");
        $display("PASS COUNT = %0d", pass_count);
        $display("FAIL COUNT = %0d", fail_count);

        if (pass_count == 6 && fail_count == 0)
            $display("PE VERIFICATION: PASS");
        else
            $display("PE VERIFICATION: FAIL");

        $display("================================");
        $finish;
    end

endmodule