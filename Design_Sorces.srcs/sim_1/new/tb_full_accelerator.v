`timescale 1ns / 1ps

module tb_full_accelerator;

    reg clk;
    reg reset;
    reg start;
    reg activation_write_enable;
    reg [3:0] activation_write_address;
    reg [127:0] activation_write_data;
    reg weight_write_enable;
    reg [3:0] weight_write_address;
    reg [127:0] weight_write_data;
    reg [511:0] bias;
    reg [4:0] requant_shift;

    wire busy;
    wire done;
    wire [127:0] output_int8;

    integer pass_count;
    integer fail_count;
    integer timeout_count;

    reg [127:0] expected_output;

    // Device Under Test
    multi_word_packed_core DUT (
        .clk(clk),
        .reset(reset),
        .start(start),
        .activation_write_enable(activation_write_enable),
        .activation_write_address(activation_write_address),
        .activation_write_data(activation_write_data),
        .weight_write_enable(weight_write_enable),
        .weight_write_address(weight_write_address),
        .weight_write_data(weight_write_data),
        .bias(bias),
        .requant_shift(requant_shift),
        .output_int8(output_int8),
        .busy(busy),
        .done(done)
    );

    // Clock generation
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // PASS reporting
    task report_pass;
        input [8*100-1:0] message;
        begin
            pass_count = pass_count + 1;
            $display("PASS: %0s | TIME=%0t", message, $time);
        end
    endtask

    // FAIL reporting
    task report_fail;
        input [8*100-1:0] message;
        begin
            fail_count = fail_count + 1;
            $display("FAIL: %0s | TIME=%0t", message, $time);
        end
    endtask

    // Internal datapath debug monitor
    always @(posedge clk) begin
        if (reset === 1'b0) begin
            $display(
                "TIME=%0t | START=%b | BUSY=%b | DONE=%b",
                $time, start, busy, done
            );

            $display(
                "ADDR=%0d | LOAD=%b | COMPUTE=%b | ACC_EN=%b",
                DUT.word_address,
                DUT.load_enable,
                DUT.compute_enable,
                DUT.accumulate_enable
            );

            $display("ACTIVATION=%032h", DUT.activation_word);
            $display("WEIGHT=%032h", DUT.weight_word);
            $display("MAC_RESULT=%0128h", DUT.mac_result);

            $display(
                "ACCUMULATOR_LANE0=%0d",
                $signed(DUT.accumulator[31:0])
            );

            $display("REQUANTIZED_OUTPUT=%032h", DUT.requantized_output);
            $display("OUTPUT_REGISTER=%032h", DUT.output_register);
            $display("----------------------------------------");
        end
    end

    // Main test sequence
    initial begin
        pass_count    = 0;
        fail_count    = 0;
        timeout_count = 0;

        reset = 1'b1;
        start = 1'b0;
        activation_write_enable = 1'b0;
        activation_write_address = 4'd0;
        activation_write_data = 128'd0;
        weight_write_enable = 1'b0;
        weight_write_address = 4'd0;
        weight_write_data = 128'd0;
        bias = 512'd0;
        requant_shift = 5'd0;

        expected_output =
            128'h14141414141414141414141414141414;

        $display("========================================");
        $display("FULL ACCELERATOR TEST STARTED");
        $display("========================================");

        // TEST 1: Reset
        repeat (3) @(negedge clk);
        #1;

        if ((busy === 1'b0) && (done === 1'b0))
            report_pass("Reset clears busy and done");
        else
            report_fail("Reset state incorrect");

        // Release reset
        @(negedge clk);
        reset = 1'b0;
        start = 1'b0;

        @(negedge clk);

        $display("Loading activation buffer");

        activation_write_enable = 1'b1;
        weight_write_enable = 1'b1;
        activation_write_address = 4'd0;
        weight_write_address = 4'd0;
        activation_write_data = {16{8'd1}};
        weight_write_data = {16{8'd2}};
        @(negedge clk);
        activation_write_address = 4'd1;
        activation_write_data = {16{8'd2}};
        @(negedge clk);
        activation_write_address = 4'd2;
        activation_write_data = {16{8'd3}};
        @(negedge clk);
        activation_write_address = 4'd3;
        activation_write_data = {16{8'd4}};

        $display("Loading weight buffer");

        weight_write_address = 4'd1;
        @(negedge clk);
        weight_write_address = 4'd2;
        @(negedge clk);
        weight_write_address = 4'd3;
        @(negedge clk);
        activation_write_enable = 1'b0;
        weight_write_enable = 1'b0;

        expected_output =
            128'h14141414141414141414141414141414;

        // TEST 2: Start pulse
        @(negedge clk);
        start = 1'b1;

        $display("Start pulse asserted at TIME=%0t", $time);

        @(negedge clk);
        start = 1'b0;

        $display("Start pulse deasserted at TIME=%0t", $time);

        // TEST 3: Wait for busy
        timeout_count = 0;

        while ((busy !== 1'b1) && (timeout_count < 10)) begin
            @(posedge clk);
            #1;
            timeout_count = timeout_count + 1;
        end

        if (busy === 1'b1)
            report_pass("Busy asserted after start");
        else
            report_fail("Busy did not assert after start");

        // TEST 4: Wait for done
        timeout_count = 0;

        while ((done !== 1'b1) && (timeout_count < 100)) begin
            @(posedge clk);
            #1;
            timeout_count = timeout_count + 1;
        end

        if (done === 1'b1)
            report_pass("Done asserted before timeout");
        else
            report_fail("Timeout waiting for done");

        // TEST 5: Compare output
        $display("========================================");
        $display("FULL ACCELERATOR OUTPUT = %032h", output_int8);
        $display("EXPECTED OUTPUT         = %032h", expected_output);
        $display("========================================");

        if (output_int8 === expected_output)
            report_pass("Output matches expected result");
        else
            report_fail("Output does not match expected result");

        // TEST 6: Check busy clears
        @(negedge clk);
        #1;

        if (busy === 1'b0)
            report_pass("Busy cleared after completion");
        else
            report_fail("Busy remained high after completion");

        // TEST 7: Check done clears
        repeat (2) @(negedge clk);
        #1;

        if (done === 1'b0)
            report_pass("Done cleared after completion");
        else
            report_fail("Done did not clear");

        // Run the same vectors again to check address and accumulator reset.
        @(negedge clk);
        start = 1'b1;
        @(negedge clk);
        start = 1'b0;

        timeout_count = 0;
        while ((done !== 1'b1) && (timeout_count < 100)) begin
            @(posedge clk);
            #1;
            timeout_count = timeout_count + 1;
        end

        if (done === 1'b1)
            report_pass("Second operation completed");
        else
            report_fail("Second operation timed out");

        if (output_int8 === expected_output)
            report_pass("Second operation starts from a clean accumulator");
        else
            report_fail("Second operation retained stale accumulation");

        $display("========================================");
        $display("FINAL TEST REPORT");
        $display("========================================");
        $display("PASS COUNT = %0d", pass_count);
        $display("FAIL COUNT = %0d", fail_count);

        if (fail_count == 0)
            $display("AUTOMATED VERIFICATION: PASS");
        else
            $display("AUTOMATED VERIFICATION: FAIL");

        if (fail_count != 0)
            $fatal(1, "Full accelerator test failed with %0d failures", fail_count);

        $display("TESTBENCH FINISHED at TIME=%0t", $time);
        $display("========================================");

        $finish;
    end

endmodule
