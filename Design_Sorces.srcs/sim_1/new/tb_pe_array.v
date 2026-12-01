`timescale 1ns / 1ps

module tb_pe_array;

    reg  [127:0] activation;
    reg  [127:0] weight;
    reg  [511:0] acc;
    wire [511:0] out;

    integer i;
    integer pass_count;
    integer fail_count;

    reg signed [7:0]  expected_a;
    reg signed [7:0]  expected_b;
    reg signed [31:0] expected_acc;
    reg signed [31:0] expected_out;

    // Device Under Test
    parllel_mac DUT (
        .activation(activation),
        .weight(weight),
        .acc(acc),
        .out(out)
    );

    initial begin

        pass_count = 0;
        fail_count = 0;

        activation = 128'd0;
        weight     = 128'd0;
        acc        = 512'd0;

        $display("========================================");
        $display("16-LANE PARALLEL MAC TEST STARTED");
        $display("========================================");

        // ------------------------------------------------
        // TEST 1: Different positive values per lane
        // ------------------------------------------------
        for (i = 0; i < 16; i = i + 1) begin
            activation[i*8 +: 8] = i + 1;
            weight[i*8 +: 8]     = 2;
            acc[i*32 +: 32]      = 0;
        end

        #10;

        for (i = 0; i < 16; i = i + 1) begin

            expected_a   = i + 1;
            expected_b   = 2;
            expected_acc = 0;
            expected_out = expected_a * expected_b + expected_acc;

            if ($signed(out[i*32 +: 32]) === expected_out) begin
                pass_count = pass_count + 1;
                $display(
                    "PASS: Lane %0d | A=%0d B=%0d OUT=%0d",
                    i,
                    expected_a,
                    expected_b,
                    $signed(out[i*32 +: 32])
                );
            end
            else begin
                fail_count = fail_count + 1;
                $display(
                    "FAIL: Lane %0d | Expected=%0d Actual=%0d",
                    i,
                    expected_out,
                    $signed(out[i*32 +: 32])
                );
            end
        end

        // ------------------------------------------------
        // TEST 2: Signed multiplication and accumulation
        // ------------------------------------------------
        for (i = 0; i < 16; i = i + 1) begin
            activation[i*8 +: 8] = -3;
            weight[i*8 +: 8]     = 5;
            acc[i*32 +: 32]      = 10;
        end

        #10;

        for (i = 0; i < 16; i = i + 1) begin

            expected_a   = -3;
            expected_b   = 5;
            expected_acc = 10;
            expected_out = expected_a * expected_b + expected_acc;

            if ($signed(out[i*32 +: 32]) === expected_out) begin
                pass_count = pass_count + 1;
                $display(
                    "PASS: Signed lane %0d | Expected=%0d Actual=%0d",
                    i,
                    expected_out,
                    $signed(out[i*32 +: 32])
                );
            end
            else begin
                fail_count = fail_count + 1;
                $display(
                    "FAIL: Signed lane %0d | Expected=%0d Actual=%0d",
                    i,
                    expected_out,
                    $signed(out[i*32 +: 32])
                );
            end
        end

        // ------------------------------------------------
        // TEST 3: Zero multiplication
        // ------------------------------------------------
        activation = 128'd0;
        weight     = 128'd0;
        acc        = 512'd0;

        #10;

        for (i = 0; i < 16; i = i + 1) begin
            if ($signed(out[i*32 +: 32]) === 0) begin
                pass_count = pass_count + 1;
            end
            else begin
                fail_count = fail_count + 1;
                $display(
                    "FAIL: Zero test lane %0d produced %0d",
                    i,
                    $signed(out[i*32 +: 32])
                );
            end
        end

        // ------------------------------------------------
        // FINAL REPORT
        // ------------------------------------------------
        $display("");
        $display("========================================");
        $display("16-LANE MAC TEST REPORT");
        $display("PASS COUNT = %0d", pass_count);
        $display("FAIL COUNT = %0d", fail_count);

        if (fail_count == 0)
            $display("PARALLEL MAC VERIFICATION: PASS");
        else
            $display("PARALLEL MAC VERIFICATION: FAIL");

        $display("========================================");

        $finish;

    end

endmodule