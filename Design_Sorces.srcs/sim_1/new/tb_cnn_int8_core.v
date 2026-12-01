`timescale 1ns / 1ps

module tb_cnn_int8_core;

    reg clk;
    reg reset;
    reg start;

    reg [127:0] activation;
    reg [127:0] weight;

    reg [511:0] bias;

    reg signed [31:0] multiplier;
    reg [5:0] shift;

    wire [511:0] accumulator_output;
    wire [127:0] output_int8;

    wire busy;
    wire done;


    cnn_int8_core DUT (

        .clk(clk),
        .reset(reset),
        .start(start),

        .activation(activation),
        .weight(weight),

        .bias(bias),

        .multiplier(multiplier),
        .shift(shift),

        .accumulator_output(accumulator_output),
        .output_int8(output_int8),

        .busy(busy),
        .done(done)

    );


    always #5 clk = ~clk;


    initial begin

        clk = 0;
        reset = 1;
        start = 0;

        activation = 128'd0;
        weight = 128'd0;
        bias = 512'd0;

        multiplier = 32'sd1;
        shift = 6'd0;


        // -------------------------------------------
        // RESET
        // -------------------------------------------

        #10;

        reset = 0;


        // -------------------------------------------
        // ACTIVATION
        // -------------------------------------------

        activation[7:0]     = 8'sd1;
        activation[15:8]    = 8'sd2;
        activation[23:16]   = 8'sd3;
        activation[31:24]   = 8'sd4;
        activation[39:32]   = 8'sd5;
        activation[47:40]   = 8'sd6;
        activation[55:48]   = 8'sd7;
        activation[63:56]   = 8'sd8;
        activation[71:64]   = 8'sd9;
        activation[79:72]   = 8'sd10;
        activation[87:80]   = 8'sd11;
        activation[95:88]   = 8'sd12;
        activation[103:96]  = 8'sd13;
        activation[111:104] = 8'sd14;
        activation[119:112] = 8'sd15;
        activation[127:120] = 8'sd16;


        // -------------------------------------------
        // WEIGHTS
        // -------------------------------------------

        weight[7:0]     = 8'sd2;
        weight[15:8]    = 8'sd2;
        weight[23:16]   = 8'sd2;
        weight[31:24]   = 8'sd2;
        weight[39:32]   = 8'sd2;
        weight[47:40]   = 8'sd2;
        weight[55:48]   = 8'sd2;
        weight[63:56]   = 8'sd2;
        weight[71:64]   = 8'sd2;
        weight[79:72]   = 8'sd2;
        weight[87:80]   = 8'sd2;
        weight[95:88]   = 8'sd2;
        weight[103:96]  = 8'sd2;
        weight[111:104] = 8'sd2;
        weight[119:112] = 8'sd2;
        weight[127:120] = 8'sd2;


        // -------------------------------------------
        // BIAS = 10 FOR ALL LANES
        // -------------------------------------------

        bias[31:0]     = 32'sd10;
        bias[63:32]    = 32'sd10;
        bias[95:64]   = 32'sd10;
        bias[127:96]  = 32'sd10;
        bias[159:128] = 32'sd10;
        bias[191:160] = 32'sd10;
        bias[223:192] = 32'sd10;
        bias[255:224] = 32'sd10;
        bias[287:256] = 32'sd10;
        bias[319:288] = 32'sd10;
        bias[351:320] = 32'sd10;
        bias[383:352] = 32'sd10;
        bias[415:384] = 32'sd10;
        bias[447:416] = 32'sd10;
        bias[479:448] = 32'sd10;
        bias[511:480] = 32'sd10;


        // -------------------------------------------
        // START
        // -------------------------------------------

        #10;

        start = 1;

        #10;

        start = 0;


        // Wait for complete controller sequence

        #80;


        // -------------------------------------------
        // CHECK INT32 ACCUMULATORS
        // -------------------------------------------

        if (accumulator_output[31:0] == 32'sd2)
            $display("ACCUMULATOR LANE 0 PASS");
        else
            $display("ACCUMULATOR LANE 0 FAIL: %d",
                     accumulator_output[31:0]);


        if (accumulator_output[511:480] == 32'sd32)
            $display("ACCUMULATOR LANE 15 PASS");
        else
            $display("ACCUMULATOR LANE 15 FAIL: %d",
                     accumulator_output[511:480]);


        // -------------------------------------------
        // CHECK REQUANTIZED OUTPUT
        // -------------------------------------------

        if (output_int8[7:0] == 8'sd12)
            $display("OUTPUT LANE 0 PASS");
        else
            $display("OUTPUT LANE 0 FAIL: %d",
                     output_int8[7:0]);


        if (output_int8[15:8] == 8'sd14)
            $display("OUTPUT LANE 1 PASS");
        else
            $display("OUTPUT LANE 1 FAIL: %d",
                     output_int8[15:8]);


        if (output_int8[127:120] == 8'sd42)
            $display("OUTPUT LANE 15 PASS");
        else
            $display("OUTPUT LANE 15 FAIL: %d",
                     output_int8[127:120]);


        $display("==============================");
        $display("INT8 CORE TEST COMPLETE");
        $display("==============================");


        #10;

        $finish;

    end


    always @(posedge clk) begin

        $display(
            "Time=%0t | start=%b | busy=%b | done=%b | accumulate=%b | requantize=%b | write=%b",
            $time,
            start,
            busy,
            done,
            DUT.accumulate_enable,
            DUT.requantize_enable,
            DUT.output_write_enable
        );

    end

endmodule