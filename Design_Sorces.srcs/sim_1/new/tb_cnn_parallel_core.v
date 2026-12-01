`timescale 1ns / 1ps

module tb_cnn_parallel_core;

    reg clk;
    reg reset;
    reg start;

    reg [127:0] activation;
    reg [127:0] weight;

    wire [511:0] accumulator_output;
    wire [127:0] output_int8;

    wire busy;
    wire done;


    cnn_parallel_core DUT (

        .clk(clk),
        .reset(reset),
        .start(start),

        .activation(activation),
        .weight(weight),

        .accumulator_output(accumulator_output),
        .output_int8(output_int8),

        .busy(busy),
        .done(done)

    );


    // Clock
    always #5 clk = ~clk;


    initial begin

        clk = 0;
        reset = 1;
        start = 0;

        activation = 128'd0;
        weight = 128'd0;


        // -----------------------------
        // RESET
        // -----------------------------

        #10;

        reset = 0;


        // -----------------------------
        // ACTIVATION VALUES
        // -----------------------------
        //
        // Lane 0  = 1
        // Lane 1  = 2
        // ...
        // Lane 15 = 16
        //
        // Lane 0 occupies [7:0]
        //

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


        // -----------------------------
        // WEIGHT VALUES
        // -----------------------------
        //
        // Every lane = 2
        //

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


        // -----------------------------
        // START
        // -----------------------------

        #10;

        start = 1;

        #10;

        start = 0;


        // Wait for controller sequence

        #80;


        // -----------------------------
        // CHECK RESULTS
        // -----------------------------

        if (accumulator_output[31:0] == 32'sd2)
            $display("LANE 0 PASS");
        else
            $display("LANE 0 FAIL: Got %d",
                     accumulator_output[31:0]);


        if (accumulator_output[63:32] == 32'sd4)
            $display("LANE 1 PASS");
        else
            $display("LANE 1 FAIL: Got %d",
                     accumulator_output[63:32]);


        if (accumulator_output[95:64] == 32'sd6)
            $display("LANE 2 PASS");
        else
            $display("LANE 2 FAIL: Got %d",
                     accumulator_output[95:64]);


        if (accumulator_output[511:480] == 32'sd32)
            $display("LANE 15 PASS");
        else
            $display("LANE 15 FAIL: Got %d",
                     accumulator_output[511:480]);


        // -----------------------------
        // DONE CHECK
        // -----------------------------

        $display("==============================");
        $display("PARALLEL CORE TEST COMPLETE");
        $display("==============================");


        #10;

        $finish;

    end


    // Useful waveform console output

    always @(posedge clk) begin

        $display(
            "Time=%0t | start=%b | busy=%b | done=%b | load=%b | compute=%b | accumulate=%b | requantize=%b | write=%b",
            $time,
            start,
            busy,
            done,
            DUT.load_enable,
            DUT.compute_enable,
            DUT.accumulate_enable,
            DUT.requantize_enable,
            DUT.output_write_enable
        );

    end

endmodule