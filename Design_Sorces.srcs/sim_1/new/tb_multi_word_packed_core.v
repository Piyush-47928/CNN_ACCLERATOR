`timescale 1ns / 1ps

module tb_multi_word_packed_core;

    reg clk;
    reg reset;
    reg start;
    reg activation_write_enable;
    reg [3:0] activation_write_address;
    reg [127:0] activation_write_data;
    reg weight_write_enable;
    reg [3:0] weight_write_address;
    reg [127:0] weight_write_data;

    wire [127:0] output_int8;
    wire busy;
    wire done;

    integer i;
    integer wait_cycles;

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
        .bias(512'd0),
        .requant_shift(5'd0),

        .output_int8(output_int8),
        .busy(busy),
        .done(done)
    );

    always #5 clk = ~clk;


    initial begin

        clk   = 1'b0;
        reset = 1'b1;
        start = 1'b0;
        activation_write_enable = 1'b0;
        activation_write_address = 4'd0;
        activation_write_data = 128'd0;
        weight_write_enable = 1'b0;
        weight_write_address = 4'd0;
        weight_write_data = 128'd0;


        /*
         * Release reset
         */

        #10;

        reset = 1'b0;

        // Load four packed activation and weight words through the DUT ports.
        @(negedge clk);
        activation_write_enable = 1'b1;
        weight_write_enable = 1'b1;
        for (i = 0; i < 4; i = i + 1) begin
            activation_write_address = i[3:0];
            weight_write_address = i[3:0];
            weight_write_data = {16{8'd2}};
            case (i)
                0: activation_write_data = {16{8'd1}};
                1: activation_write_data = {16{8'd2}};
                2: activation_write_data = {16{8'd3}};
                3: activation_write_data = {16{8'd4}};
                default: activation_write_data = 128'd0;
            endcase
            @(negedge clk);
        end
        activation_write_enable = 1'b0;
        weight_write_enable = 1'b0;

        start = 1'b1;

        #10;

        start = 1'b0;


        /*
         * Wait for completion
         */

        wait_cycles = 0;
        while ((done !== 1'b1) && (wait_cycles < 100)) begin
            @(posedge clk);
            #1;
            wait_cycles = wait_cycles + 1;
        end

        if (done !== 1'b1)
            $fatal(1, "Timed out waiting for packed-core done");

        #1;


        /*
         * ================================================
         * CHECK RESULTS
         * ================================================
         */

        $display("==============================");
        $display("PACKED MEMORY CORE TEST");
        $display("==============================");


        for (i = 0; i < 16; i = i + 1) begin

            if ($signed(output_int8[i*8 +: 8]) == 8'sd20)

                $display(
                    "Lane %0d PASS: Output = %0d",
                    i,
                    $signed(output_int8[i*8 +: 8])
                );

            else

                $fatal(1, "Lane %0d failed: output = %0d, expected 20",
                    i, $signed(output_int8[i*8 +: 8]));

        end


        /*
         * Complete 128-bit comparison
         */

        if (output_int8 == 128'h14141414141414141414141414141414)

            $display("PACKED MEMORY ACCUMULATION PASS");

        else
            $fatal(1, "Packed output mismatch: %h", output_int8);


        $display("All 16 output lanes passed.");
        $display("==============================");


        #10;

        $finish;

    end

endmodule
