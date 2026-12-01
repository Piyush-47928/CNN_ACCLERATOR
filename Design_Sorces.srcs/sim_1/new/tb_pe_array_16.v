`timescale 1ns / 1ps

module tb_pe_array_16;

    reg clk;
    reg reset;
    reg enable;
    reg clear_acc;

    reg [127:0] activation;
    reg [127:0] weight;

    wire [511:0] accumulator;

    integer i;
    integer pass_count;
    integer fail_count;
    integer expected_value;

    pe_array_16 DUT (
        .clk         (clk),
        .reset       (reset),
        .enable      (enable),
        .clear_acc   (clear_acc),
        .activation  (activation),
        .weight      (weight),
        .accumulator (accumulator)
    );

    // 10 ns clock period.
    initial clk = 1'b0;
    always #5 clk = ~clk;

    task check_lane;
        input integer lane;
        input integer expected;
        input [8*32-1:0] test_name;

        reg signed [31:0] actual;

        begin
            actual = accumulator[lane*32 +: 32];

            if (actual === expected) begin
                $display(
                    "PASS: %0s | Lane=%0d Expected=%0d Actual=%0d",
                    test_name, lane, expected, actual
                );
                pass_count = pass_count + 1;
            end
            else begin
                $display(
                    "FAIL: %0s | Lane=%0d Expected=%0d Actual=%0d",
                    test_name, lane, expected, actual
                );
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        reset       = 1'b0;
        enable      = 1'b0;
        clear_acc   = 1'b0;
        activation  = 128'd0;
        weight      = 128'd0;

        pass_count  = 0;
        fail_count  = 0;

        $display("========================================");
        $display("16-PE ARRAY TEST STARTED");
        $display("========================================");

        // Test 1: Reset all 16 accumulators.
        @(negedge clk);
        reset = 1'b1;

        @(posedge clk);
        #1;

        for (i = 0; i < 16; i = i + 1)
            check_lane(i, 0, "Reset");

        // Test 2: Lane i calculates (i+1) * 2.
        @(negedge clk);
        reset     = 1'b0;
        enable    = 1'b1;
        clear_acc = 1'b0;

        for (i = 0; i < 16; i = i + 1) begin
            activation[i*8 +: 8] = i + 1;
            weight[i*8 +: 8]     = 8'd2;
        end

        @(posedge clk);
        #1;

        for (i = 0; i < 16; i = i + 1)
            check_lane(i, 2*(i+1), "Positive MAC");

        // Test 3: Add (i+1) * 1 to each accumulator.
        @(negedge clk);

        for (i = 0; i < 16; i = i + 1) begin
            activation[i*8 +: 8] = i + 1;
            weight[i*8 +: 8]     = 8'd1;
        end

        @(posedge clk);
        #1;

        for (i = 0; i < 16; i = i + 1)
            check_lane(i, 3*(i+1), "Accumulation");

        // Test 4: Add (-3) * 5 to each accumulator.
        @(negedge clk);

        for (i = 0; i < 16; i = i + 1) begin
            activation[i*8 +: 8] = -8'sd3;
            weight[i*8 +: 8]     = 8'd5;
        end

        @(posedge clk);
        #1;

        for (i = 0; i < 16; i = i + 1)
            check_lane(i, 3*(i+1)-15, "Signed MAC");

        // Test 5: Disabled array must retain every value.
        @(negedge clk);
        enable = 1'b0;

        for (i = 0; i < 16; i = i + 1) begin
            activation[i*8 +: 8] = 8'd10;
            weight[i*8 +: 8]     = 8'd10;
        end

        @(posedge clk);
        #1;

        for (i = 0; i < 16; i = i + 1)
            check_lane(i, 3*(i+1)-15, "Disabled hold");

        // Test 6: Clear all 16 accumulators.
        @(negedge clk);
        clear_acc = 1'b1;

        @(posedge clk);
        #1;

        for (i = 0; i < 16; i = i + 1)
            check_lane(i, 0, "Clear accumulator");

        @(negedge clk);
        clear_acc = 1'b0;

        $display("========================================");
        $display("16-PE ARRAY TEST REPORT");
        $display("PASS COUNT = %0d", pass_count);
        $display("FAIL COUNT = %0d", fail_count);

        if (pass_count == 96 && fail_count == 0)
            $display("16-PE ARRAY VERIFICATION: PASS");
        else
            $display("16-PE ARRAY VERIFICATION: FAIL");

        $display("========================================");
        $finish;
    end

endmodule