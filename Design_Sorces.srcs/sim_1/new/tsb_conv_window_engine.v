`timescale 1ns / 1ps

module tsb_conv_window_engine;

    reg clk = 0;
    reg reset = 1;
    reg start = 0;

    reg [199:0] feature_map;
    reg [71:0] kernel;

    wire signed [31:0] result;
    wire result_valid;
    wire done;
    wire busy;

    integer i;
    integer index;
    integer pass_count = 0;
    integer fail_count = 0;
    integer timeout_count = 0;

    reg signed [31:0] expected [0:8];

    conv_window_engine dut (
        .clk(clk),
        .reset(reset),
        .start(start),
        .feature_map(feature_map),
        .kernel(kernel),
        .result(result),
        .result_valid(result_valid),
        .done(done),
        .busy(busy)
    );

    always #5 clk = ~clk;

    initial begin
        $display("CONVOLUTION WINDOW ENGINE TEST");

        // Feature map contains values 0 through 24.
        for (i = 0; i < 25; i = i + 1)
            feature_map[i*8 +: 8] = i;

        // Nine signed INT8 weights, all equal to 1.
        for (i = 0; i < 9; i = i + 1)
            kernel[i*8 +: 8] = 8'd1;

        expected[0] = 54;
        expected[1] = 63;
        expected[2] = 72;
        expected[3] = 99;
        expected[4] = 108;
        expected[5] = 117;
        expected[6] = 144;
        expected[7] = 153;
        expected[8] = 162;

        repeat (2) @(posedge clk);
        #1;
        reset = 0;

        @(negedge clk);
        start = 1;

        @(negedge clk);
        start = 0;

        index = 0;

        while ((index < 9) && (timeout_count < 100)) begin
            @(negedge clk);
            timeout_count = timeout_count + 1;

            if (result_valid) begin
                if (result === expected[index]) begin
                    $display(
                        "PASS: Window %0d expected=%0d actual=%0d",
                        index, expected[index], result
                    );
                    pass_count = pass_count + 1;
                end else begin
                    $display(
                        "FAIL: Window %0d expected=%0d actual=%0d",
                        index, expected[index], result
                    );
                    fail_count = fail_count + 1;
                end

                index = index + 1;
            end
        end

        if (index != 9) begin
            $display("FAIL: Timeout; received only %0d results", index);
            fail_count = fail_count + 1;
        end

        // Check completion after the final result.
        if (index == 9 && done) begin
            $display("PASS: Done asserted with final result");
            pass_count = pass_count + 1;
        end else if (index == 9) begin
            // done and result_valid are registered together.
            // Check done at the next positive edge if needed.
            @(posedge clk);
            #1;
            if (done) begin
                $display("PASS: Done asserted");
                pass_count = pass_count + 1;
            end else begin
                $display("FAIL: Done was not asserted");
                fail_count = fail_count + 1;
            end
        end

        $display("----------------------------------");
        $display("PASS COUNT = %0d", pass_count);
        $display("FAIL COUNT = %0d", fail_count);

        if (fail_count == 0 && pass_count == 10)
            $display("CONV WINDOW ENGINE VERIFICATION: PASS");
        else
            $display("CONV WINDOW ENGINE VERIFICATION: FAIL");

        $finish;
    end

endmodule