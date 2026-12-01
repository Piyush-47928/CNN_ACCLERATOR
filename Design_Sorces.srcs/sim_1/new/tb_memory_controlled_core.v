`timescale 1ns / 1ps

module tb_memory_controlled_core;

    reg clk;
    reg reset;
    reg start;

    reg [127:0] activation_input;
    reg [127:0] weight_input;

    reg [511:0] bias;

    reg signed [31:0] multiplier;
    reg [5:0] shift;

    wire [127:0] output_data;

    wire busy;
    wire done;


    memory_controlled_core DUT (

        .clk(clk),
        .reset(reset),
        .start(start),

        .activation_input(activation_input),
        .weight_input(weight_input),

        .bias(bias),

        .multiplier(multiplier),
        .shift(shift),

        .output_data(output_data),

        .busy(busy),
        .done(done)

    );


    always #5 clk = ~clk;


    initial begin

        clk = 0;
        reset = 1;
        start = 0;

        activation_input = 128'd0;
        weight_input = 128'd0;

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

        activation_input[7:0]     = 8'sd1;
        activation_input[15:8]    = 8'sd2;
        activation_input[23:16]   = 8'sd3;
        activation_input[31:24]   = 8'sd4;
        activation_input[39:32]   = 8'sd5;
        activation_input[47:40]   = 8'sd6;
        activation_input[55:48]   = 8'sd7;
        activation_input[63:56]   = 8'sd8;
        activation_input[71:64]   = 8'sd9;
        activation_input[79:72]   = 8'sd10;
        activation_input[87:80]   = 8'sd11;
        activation_input[95:88]   = 8'sd12;
        activation_input[103:96]  = 8'sd13;
        activation_input[111:104] = 8'sd14;
        activation_input[119:112] = 8'sd15;
        activation_input[127:120] = 8'sd16;


        // -------------------------------------------
        // WEIGHTS = 2
        // -------------------------------------------

        weight_input[7:0]     = 8'sd2;
        weight_input[15:8]    = 8'sd2;
        weight_input[23:16]   = 8'sd2;
        weight_input[31:24]   = 8'sd2;
        weight_input[39:32]   = 8'sd2;
        weight_input[47:40]   = 8'sd2;
        weight_input[55:48]   = 8'sd2;
        weight_input[63:56]   = 8'sd2;
        weight_input[71:64]   = 8'sd2;
        weight_input[79:72]   = 8'sd2;
        weight_input[87:80]   = 8'sd2;
        weight_input[95:88]   = 8'sd2;
        weight_input[103:96]  = 8'sd2;
        weight_input[111:104] = 8'sd2;
        weight_input[119:112] = 8'sd2;
        weight_input[127:120] = 8'sd2;


        // -------------------------------------------
        // ZERO BIAS
        // -------------------------------------------

        bias = 512'd0;


        // -------------------------------------------
        // MULTIPLIER / SHIFT
        // -------------------------------------------

        multiplier = 32'sd1;
        shift = 6'd0;


        // -------------------------------------------
        // START
        // -------------------------------------------

        #10;

        start = 1;

        #10;

        start = 0;


        // Wait for complete operation

        #80;


        // -------------------------------------------
        // CHECK OUTPUT
        // -------------------------------------------

        if (output_data[7:0] == 8'sd2)
            $display("MEMORY CORE LANE 0 PASS");
        else
            $display(
                "MEMORY CORE LANE 0 FAIL: Got %d",
                output_data[7:0]
            );


        if (output_data[15:8] == 8'sd4)
            $display("MEMORY CORE LANE 1 PASS");
        else
            $display(
                "MEMORY CORE LANE 1 FAIL: Got %d",
                output_data[15:8]
            );


        if (output_data[127:120] == 8'sd32)
            $display("MEMORY CORE LANE 15 PASS");
        else
            $display(
                "MEMORY CORE LANE 15 FAIL: Got %d",
                output_data[127:120]
            );


        $display("==============================");
        $display("MEMORY CONTROLLED CORE TEST");
        $display("COMPLETE");
        $display("==============================");


        #10;

        $finish;

    end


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