`timescale 1ns / 1ps

module tsb_pointwise_conv1x1_multi;

    reg clk;
    reg reset;
    reg start;

    reg [23:0] activation_data;
    reg [95:0] weight_data;

    wire [127:0] results;
    wire done;

    integer pass_count;
    integer fail_count;

    pointwise_conv1x1_multi DUT (
        .clk             (clk),
        .reset           (reset),
        .start            (start),
        .activation_data  (activation_data),
        .weight_data      (weight_data),
        .results          (results),
        .done             (done)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    // Store one signed INT8 weight in the selected output channel.
    task set_weight;
        input integer output_channel;
        input integer input_channel;
        input signed [7:0] value;

        begin
            weight_data[
                (output_channel*24) + (input_channel*8) +: 8
            ] = value;
        end
    endtask

    task check_lane;
        input integer lane;
        input signed [31:0] expected;
        input [8*32-1:0] test_name;

        reg signed [31:0] actual;

        begin
            actual = $signed(results[lane*32 +: 32]);

            if (actual === expected) begin
                $display(
                    "PASS: %0s | Expected=%0d Actual=%0d",
                    test_name, expected, actual
                );
                pass_count = pass_count + 1;
            end
            else begin
                $display(
                    "FAIL: %0s | Expected=%0d Actual=%0d",
                    test_name, expected, actual
                );
                fail_count = fail_count + 1;
            end
        end
    endtask

    task check_all_outputs;
        input signed [31:0] expected0;
        input signed [31:0] expected1;
        input signed [31:0] expected2;
        input signed [31:0] expected3;
        input [8*32-1:0] test_name;

        begin
            if (done !== 1'b1) begin
                $display("FAIL: %0s | done was not asserted", test_name);
                fail_count = fail_count + 1;
            end
            else begin
                pass_count = pass_count + 1;
                $display("PASS: %0s | done asserted", test_name);
            end

            check_lane(0, expected0, "Output 0");
            check_lane(1, expected1, "Output 1");
            check_lane(2, expected2, "Output 2");
            check_lane(3, expected3, "Output 3");
        end
    endtask

    initial begin
        reset           = 1'b0;
        start           = 1'b0;
        activation_data = 24'd0;
        weight_data     = 96'd0;

        pass_count = 0;
        fail_count = 0;

        $display("========================================");
        $display("MULTI-OUTPUT POINTWISE TEST STARTED");
        $display("========================================");

        // Test 1: Reset.
        @(negedge clk);
        reset = 1'b1;

        @(posedge clk);
        #1;

        if ((results === 128'd0) && (done === 1'b0)) begin
            $display("PASS: Reset");
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: Reset");
            fail_count = fail_count + 1;
        end

        @(negedge clk);
        reset = 1'b0;

        // Test 2:
        // Activations = [1, 2, 3]
        //
        // Output 0 weights = [4, 5, 6]   => 32
        // Output 1 weights = [-1, 2, -3] => -6
        // Output 2 weights = [0, 0, 0]   => 0
        // Output 3 weights = [1, 1, 1]   => 6

        activation_data[7:0]   = 8'sd1;
        activation_data[15:8]  = 8'sd2;
        activation_data[23:16] = 8'sd3;

        set_weight(0, 0,  8'sd4);
        set_weight(0, 1,  8'sd5);
        set_weight(0, 2,  8'sd6);

        set_weight(1, 0, -8'sd1);
        set_weight(1, 1,  8'sd2);
        set_weight(1, 2, -8'sd3);

        set_weight(2, 0, 8'sd0);
        set_weight(2, 1, 8'sd0);
        set_weight(2, 2, 8'sd0);

        set_weight(3, 0, 8'sd1);
        set_weight(3, 1, 8'sd1);
        set_weight(3, 2, 8'sd1);

        start = 1'b1;

        @(posedge clk);
        #1;

        check_all_outputs(
            32'sd32,
            -32'sd6,
            32'sd0,
            32'sd6,
            "Mixed output vector"
        );

        @(negedge clk);
        start = 1'b0;

        // Test 3:
        // Activations = [-2, 3, -4]
        //
        // Output 0 weights = [5, -2, 1]  => -20
        // Output 1 weights = [2, 2, 2]   => -6
        // Output 2 weights = [-1,-1,-1]  => 3
        // Output 3 weights = [0, 7, 0]   => 21

        activation_data[7:0]   = -8'sd2;
        activation_data[15:8]  =  8'sd3;
        activation_data[23:16] = -8'sd4;

        set_weight(0, 0,  8'sd5);
        set_weight(0, 1, -8'sd2);
        set_weight(0, 2,  8'sd1);

        set_weight(1, 0, 8'sd2);
        set_weight(1, 1, 8'sd2);
        set_weight(1, 2, 8'sd2);

        set_weight(2, 0, -8'sd1);
        set_weight(2, 1, -8'sd1);
        set_weight(2, 2, -8'sd1);

        set_weight(3, 0, 8'sd0);
        set_weight(3, 1, 8'sd7);
        set_weight(3, 2, 8'sd0);

        start = 1'b1;

        @(posedge clk);
        #1;

        check_all_outputs(
            -32'sd20,
            -32'sd6,
            32'sd3,
            32'sd21,
            "Signed output vector"
        );

        @(negedge clk);
        start = 1'b0;

        // Test 4: done must return low.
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
        $display("MULTI-OUTPUT POINTWISE TEST REPORT");
        $display("PASS COUNT = %0d", pass_count);
        $display("FAIL COUNT = %0d", fail_count);

        if ((pass_count == 15) && (fail_count == 0))
            $display("MULTI-OUTPUT POINTWISE VERIFICATION: PASS");
        else
            $display("MULTI-OUTPUT POINTWISE VERIFICATION: FAIL");

        $display("========================================");
        $finish;
    end

endmodule