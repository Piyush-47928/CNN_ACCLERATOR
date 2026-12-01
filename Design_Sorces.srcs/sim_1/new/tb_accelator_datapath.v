`timescale 1ns/ 1ps

module tb_accelator_datapath;

    reg  [127:0] activation;
    reg  [127:0] weight;
    reg  [511:0] acc;
    wire [511:0] result;

    integer i;

    reg signed [7:0]  act_value;
    reg signed [7:0]  weight_value;
    reg signed [31:0] acc_value;
    reg signed [31:0] expected_value;
    reg signed [31:0] actual_value;

    accelator_datapath DUT (
        .activation(activation),
        .weight(weight),
        .acc(acc),
        .result(result)
    );

    initial begin

        activation = 128'd0;
        weight     = 128'd0;
        acc        = 512'd0;

        #10;

        // Test 1: 16 independent lanes

        for (i = 0; i < 16; i = i + 1) begin

            activation[i*8 +: 8] = i + 1;
            weight[i*8 +: 8]     = 2;
            acc[i*32 +: 32]      = 10;

        end

        #10;

        for (i = 0; i < 16; i = i + 1) begin

            act_value    = activation[i*8 +: 8];
            weight_value = weight[i*8 +: 8];
            acc_value    = acc[i*32 +: 32];

            expected_value =
                acc_value + (act_value * weight_value);

            actual_value =
                result[i*32 +: 32];

            if (actual_value == expected_value) begin

                $display(
                    "LANE %0d PASS: A=%0d B=%0d ACC=%0d RESULT=%0d",
                    i,
                    act_value,
                    weight_value,
                    acc_value,
                    actual_value
                );

            end
            else begin

                $display(
                    "LANE %0d FAIL: Expected=%0d Actual=%0d",
                    i,
                    expected_value,
                    actual_value
                );

            end

        end

        // Test 2: Signed arithmetic

        activation[7:0]  = -5;
        weight[7:0]      = 3;
        acc[31:0]        = 20;

        activation[15:8] = 5;
        weight[15:8]     = -3;
        acc[63:32]       = 20;

        #10;

        if ($signed(result[31:0]) == 5)
            $display("SIGNED TEST LANE 0 PASS");
        else
            $display(
                "SIGNED TEST LANE 0 FAIL: Expected=5 Actual=%0d",
                $signed(result[31:0])
            );

        if ($signed(result[63:32]) == 5)
            $display("SIGNED TEST LANE 1 PASS");
        else
            $display(
                "SIGNED TEST LANE 1 FAIL: Expected=5 Actual=%0d",
                $signed(result[63:32])
            );

        // Test 3: Boundary values

        activation[7:0] = 127;
        weight[7:0]     = 127;
        acc[31:0]       = 0;

        activation[15:8] = -128;
        weight[15:8]     = 127;
        acc[63:32]       = 0;

        #10;

        if ($signed(result[31:0]) == 16129)
            $display("BOUNDARY TEST LANE 0 PASS");
        else
            $display(
                "BOUNDARY TEST LANE 0 FAIL: Expected=16129 Actual=%0d",
                $signed(result[31:0])
            );

        if ($signed(result[63:32]) == -16256)
            $display("BOUNDARY TEST LANE 1 PASS");
        else
            $display(
                "BOUNDARY TEST LANE 1 FAIL: Expected=-16256 Actual=%0d",
                $signed(result[63:32])
            );

        $display("-----------------------------------------");
        $display("ACCELERATOR DATAPATH TEST COMPLETE");
        $display("-----------------------------------------");

        #10;

        $finish;

    end

endmodule