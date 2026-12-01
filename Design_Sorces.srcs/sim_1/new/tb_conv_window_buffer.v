`timescale 1ns / 1ps

module tb_conv_window_buffer;

    reg clk;
    reg reset;
    reg load_en;
    reg [71:0] window_in;

    wire [71:0] window_out;
    wire valid;

    integer pass_count;
    integer fail_count;

    conv_window_buffer DUT (
        .clk(clk),
        .reset(reset),
        .load_en(load_en),
        .window_in(window_in),
        .window_out(window_out),
        .valid(valid)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    task check_window;
        input [71:0] expected;
        input expected_valid;
        input [8*32-1:0] test_name;
        begin
            if ((window_out === expected) &&
                (valid === expected_valid)) begin
                $display(
                    "PASS: %0s | Valid=%b",
                    test_name, valid
                );
                pass_count = pass_count + 1;
            end
            else begin
                $display(
                    "FAIL: %0s | Expected=%018h Actual=%018h ExpectedValid=%b ActualValid=%b",
                    test_name, expected, window_out,
                    expected_valid, valid
                );
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        reset = 1'b0;
        load_en = 1'b0;
        window_in = 72'b0;
        pass_count = 0;
        fail_count = 0;

        $display("========================================");
        $display("3x3 WINDOW BUFFER TEST STARTED");
        $display("========================================");

        // Test 1: Reset
        @(negedge clk);
        reset = 1'b1;

        @(posedge clk);
        #1;
        check_window(72'b0, 1'b0, "Reset clears output");

        @(negedge clk);
        reset = 1'b0;

        // Test 2: Load values 1 through 9.
        @(negedge clk);
        load_en = 1'b1;
        window_in = 72'h090807060504030201;

        @(posedge clk);
        #1;
        check_window(
            72'h090807060504030201,
            1'b1,
            "Loads values 1 through 9"
        );

        // Test 3: Hold output when load_en is low.
        @(negedge clk);
        load_en = 1'b0;
        window_in = 72'hFFEEDDCCBBAA998877;

        @(posedge clk);
        #1;
        check_window(
            72'h090807060504030201,
            1'b1,
            "Output holds without load"
        );

        // Test 4: Load a new window with signed bit patterns.
        @(negedge clk);
        load_en = 1'b1;
        window_in = 72'h807F00FFFE01020304;

        @(posedge clk);
        #1;
        check_window(
            72'h807F00FFFE01020304,
            1'b1,
            "Loads signed INT8 bit patterns"
        );

        // Test 5: Load an all-zero window.
        @(negedge clk);
        window_in = 72'b0;

        @(posedge clk);
        #1;
        check_window(
            72'b0,
            1'b1,
            "Loads zero window"
        );

        // Test 6: Reset after loading.
        @(negedge clk);
        load_en = 1'b0;
        reset = 1'b1;

        @(posedge clk);
        #1;
        check_window(
            72'b0,
            1'b0,
            "Reset clears valid and output"
        );

        $display("========================================");
        $display("3x3 WINDOW BUFFER TEST REPORT");
        $display("PASS COUNT = %0d", pass_count);
        $display("FAIL COUNT = %0d", fail_count);

        if ((pass_count == 6) && (fail_count == 0))
            $display("CONV WINDOW BUFFER VERIFICATION: PASS");
        else
            $display("CONV WINDOW BUFFER VERIFICATION: FAIL");

        $display("========================================");
        $finish;
    end

endmodule