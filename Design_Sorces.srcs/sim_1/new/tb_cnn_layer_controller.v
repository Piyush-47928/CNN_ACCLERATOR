`timescale 1ns / 1ps

module tb_cnn_layer_controller;

    reg clk;
    reg reset;
    reg start;

    wire conv1_enable;
    wire relu1_enable;
    wire pool1_enable;

    wire dw_conv2_enable;
    wire pw_conv2_enable;
    wire relu2_enable;
    wire pool2_enable;

    wire dw_conv3_enable;
    wire pw_conv3_enable;
    wire relu3_enable;

    wire dw_conv4_enable;
    wire pw_conv4_enable;
    wire relu4_enable;

    wire gap_enable;
    wire fc_enable;

    wire busy;
    wire done;


    cnn_layer_controller DUT (

        .clk(clk),
        .reset(reset),
        .start(start),

        .conv1_enable(conv1_enable),
        .relu1_enable(relu1_enable),
        .pool1_enable(pool1_enable),

        .dw_conv2_enable(dw_conv2_enable),
        .pw_conv2_enable(pw_conv2_enable),
        .relu2_enable(relu2_enable),
        .pool2_enable(pool2_enable),

        .dw_conv3_enable(dw_conv3_enable),
        .pw_conv3_enable(pw_conv3_enable),
        .relu3_enable(relu3_enable),

        .dw_conv4_enable(dw_conv4_enable),
        .pw_conv4_enable(pw_conv4_enable),
        .relu4_enable(relu4_enable),

        .gap_enable(gap_enable),
        .fc_enable(fc_enable),

        .busy(busy),
        .done(done)

    );


    //========================================================
    // CLOCK
    //========================================================

    always #5 clk = ~clk;


    //========================================================
    // TEST
    //========================================================

    initial begin

        clk = 0;
        reset = 1;
        start = 0;

        #20;

        reset = 0;

        #10;

        start = 1;

        #10;

        start = 0;


        wait(done);

        #10;

        $display("======================================");
        $display("CNN LAYER CONTROLLER PASS");
        $display("======================================");

        $finish;

    end


    //========================================================
    // MONITOR
    //========================================================

    always @(posedge clk) begin

        if (conv1_enable)
            $display("CONV1");

        if (relu1_enable)
            $display("RELU1");

        if (pool1_enable)
            $display("POOL1");

        if (dw_conv2_enable)
            $display("DW_CONV2");

        if (pw_conv2_enable)
            $display("PW_CONV2");

        if (relu2_enable)
            $display("RELU2");

        if (pool2_enable)
            $display("POOL2");

        if (dw_conv3_enable)
            $display("DW_CONV3");

        if (pw_conv3_enable)
            $display("PW_CONV3");

        if (relu3_enable)
            $display("RELU3");

        if (dw_conv4_enable)
            $display("DW_CONV4");

        if (pw_conv4_enable)
            $display("PW_CONV4");

        if (relu4_enable)
            $display("RELU4");

        if (gap_enable)
            $display("GAP");

        if (fc_enable)
            $display("FC");

        if (done)
            $display("DONE");

    end

endmodule