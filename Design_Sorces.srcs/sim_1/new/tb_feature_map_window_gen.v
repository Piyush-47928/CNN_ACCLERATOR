`timescale 1ns / 1ps

module tb_feature_map_window_gen;

    reg clk;
    reg reset;
    reg start;
    reg [199:0] feature_map;

    wire [71:0] window_out;
    wire valid;
    wire done;
    wire busy;

    integer i;
    integer window_count;
    integer pass_count;
    integer fail_count;

    reg [71:0] expected_window;

    feature_map_window_gen #(
        .MAP_WIDTH(5),
        .MAP_HEIGHT(5)
    ) DUT (
        .clk(clk),
        .reset(reset),
        .start(start),
        .feature_map(feature_map),
        .window_out(window_out),
        .valid(valid),
        .done(done),
        .busy(busy)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    // Expected 3x3 window for each output position.
    function [71:0] expected_for;
        input integer n;
        begin
            case (n)
                0: expected_for = 72'h0C0B0A070605020100;
                1: expected_for = 72'h0D0C0B080706030201;
                2: expected_for = 72'h0E0D0C090807040302;
                3: expected_for = 72'h11100F0C0B0A070605;
                4: expected_for = 72'h1211100D0C0B080706;
                5: expected_for = 72'h1312110E0D0C090807;
                6: expected_for = 72'h16151411100F0C0B0A;
                7: expected_for = 72'h1716151211100D0C0B;
                8: expected_for = 72'h1817161312110E0D0C;
                default: expected_for = 72'b0;
            endcase
        end
    endfunction

    initial begin
        reset = 1'b0;
        start = 1'b0;
        feature_map = 200'b0;

        window_count = 0;
        pass_count = 0;
        fail_count = 0;

        $display("========================================");
        $display("FEATURE MAP WINDOW GENERATOR TEST");
        $display("========================================");

        // Load a 5x5 feature map containing values 0 through 24.
        // Address 0 is in bits [7:0]; address 24 is [199:192].
        for (i = 0; i < 25; i = i + 1)
            feature_map[i*8 +: 8] = i;

        // Test 1: Reset
        @(negedge clk);
        reset = 1'b1;

        @(posedge clk);
        #1;

        if ((window_out === 72'b0) &&
            (valid === 1'b0) &&
            (done === 1'b0) &&
            (busy === 1'b0)) begin
            $display("PASS: Reset");
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: Reset");
            fail_count = fail_count + 1;
        end

        @(negedge clk);
        reset = 1'b0;

        // Start the window sequence.
        @(negedge clk);
        start = 1'b1;

        @(negedge clk);
        start = 1'b0;

        // Test 2-10: Check all nine windows in row-major order.
        for (i = 0; i < 9; i = i + 1) begin
            @(negedge clk);
            #1;

            expected_window = expected_for(i);

            if (valid !== 1'b1) begin
                $display(
                    "FAIL: Window %0d not marked valid",
                    i
                );
                fail_count = fail_count + 1;
            end
            else if (window_out !== expected_window) begin
                $display(
                    "FAIL: Window %0d | Expected=%018h Actual=%018h",
                    i, expected_window, window_out
                );
                fail_count = fail_count + 1;
            end
            else begin
                $display(
                    "PASS: Window %0d | Data=%018h",
                    i, window_out
                );
                pass_count = pass_count + 1;
            end

            // done must be asserted only for the final window.
            if (i == 8) begin
                if (done === 1'b1) begin
                    $display("PASS: Done on final window");
                    pass_count = pass_count + 1;
                end
                else begin
                    $display("FAIL: Done missing on final window");
                    fail_count = fail_count + 1;
                end
            end
            else begin
                if (done === 1'b0) begin
                    pass_count = pass_count + 1;
                end
                else begin
                    $display(
                        "FAIL: Done asserted too early at window %0d",
                        i
                    );
                    fail_count = fail_count + 1;
                end
            end

            window_count = window_count + 1;
        end

        // Test 11: Generator should be idle after the last window.
        @(negedge clk);
        #1;

        if ((busy === 1'b0) && (valid === 1'b0)) begin
            $display("PASS: Generator returns to idle");
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: Generator did not return to idle");
            fail_count = fail_count + 1;
        end

        $display("========================================");
        $display("WINDOW GENERATOR TEST REPORT");
        $display("WINDOWS CHECKED = %0d", window_count);
        $display("PASS COUNT = %0d", pass_count);
        $display("FAIL COUNT = %0d", fail_count);

        if ((window_count == 9) &&
            (pass_count == 20) &&
            (fail_count == 0))
            $display("WINDOW GENERATOR VERIFICATION: PASS");
        else
            $display("WINDOW GENERATOR VERIFICATION: FAIL");

        $display("========================================");
        $finish;
    end

endmodule