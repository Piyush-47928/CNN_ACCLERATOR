`timescale 1ns / 1ps

module tb_memory_pe_top;

    reg clk;
    reg reset;
    reg start;
    reg clear_acc;

    reg activation_write_en;
    reg [3:0] activation_write_addr;
    reg [127:0] activation_write_data;

    reg weight_write_en;
    reg [3:0] weight_write_addr;
    reg [127:0] weight_write_data;

    reg [3:0] activation_read_addr;
    reg [3:0] weight_read_addr;

    wire [511:0] accumulator;
    wire done;
    wire busy;

    integer i;
    integer pass_count;
    integer fail_count;
    reg [127:0] test_activations;
    reg [127:0] test_weights;
    reg signed [31:0] actual_lane;
    reg signed [31:0] expected_lane;

    memory_pe_top DUT (
        .clk(clk),
        .reset(reset),
        .start(start),
        .clear_acc(clear_acc),

        .activation_write_en(activation_write_en),
        .activation_write_addr(activation_write_addr),
        .activation_write_data(activation_write_data),

        .weight_write_en(weight_write_en),
        .weight_write_addr(weight_write_addr),
        .weight_write_data(weight_write_data),

        .activation_read_addr(activation_read_addr),
        .weight_read_addr(weight_read_addr),

        .accumulator(accumulator),
        .done(done),
        .busy(busy)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    // Write a single activation word.
    task write_activation;
        input [3:0] addr;
        input [127:0] value;
        begin
            @(negedge clk);
            activation_write_en   = 1'b1;
            activation_write_addr = addr;
            activation_write_data = value;

            @(negedge clk);
            activation_write_en = 1'b0;
        end
    endtask

    // Write a single weight word.
    task write_weight;
        input [3:0] addr;
        input [127:0] value;
        begin
            @(negedge clk);
            weight_write_en   = 1'b1;
            weight_write_addr = addr;
            weight_write_data = value;

            @(negedge clk);
            weight_write_en = 1'b0;
        end
    endtask

    initial begin
        reset = 1'b0;
        start = 1'b0;
        clear_acc = 1'b0;

        activation_write_en = 1'b0;
        activation_write_addr = 4'd0;
        activation_write_data = 128'd0;

        weight_write_en = 1'b0;
        weight_write_addr = 4'd0;
        weight_write_data = 128'd0;

        activation_read_addr = 4'd0;
        weight_read_addr = 4'd0;

        pass_count = 0;
        fail_count = 0;

        test_activations = 128'd0;
        test_weights = 128'd0;

        $display("========================================");
        $display("MEMORY-TO-PE ARRAY TEST STARTED");
        $display("========================================");

        // Reset the design.
        @(negedge clk);
        reset = 1'b1;

        @(posedge clk);
        #1;

        if (accumulator === 512'd0) begin
            $display("PASS: Accumulators reset to zero");
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: Accumulator reset");
            fail_count = fail_count + 1;
        end

        @(negedge clk);
        reset = 1'b0;

        // Lane i activation = i+1.
        // Every lane weight = 2.
        for (i = 0; i < 16; i = i + 1) begin
            test_activations[i*8 +: 8] = i + 1;
            test_weights[i*8 +: 8] = 8'd2;
        end

        // Load both memories at address zero.
        write_activation(4'd0, test_activations);
        write_weight(4'd0, test_weights);

        // Select the words to compute.
        activation_read_addr = 4'd0;
        weight_read_addr = 4'd0;

        // Start a single parallel MAC operation.
        @(negedge clk);
        start = 1'b1;

        @(negedge clk);
        start = 1'b0;

        // Wait for computation to finish.
        wait (done === 1'b1);
        #1;

        if (done === 1'b1) begin
            $display("PASS: Computation completed");
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: Completion signal");
            fail_count = fail_count + 1;
        end

        // Verify every lane:
        // accumulator[i] = (i+1) * 2
        for (i = 0; i < 16; i = i + 1) begin
            actual_lane = accumulator[i*32 +: 32];
            expected_lane = (i + 1) * 2;

            if (actual_lane === expected_lane) begin
                $display(
                    "PASS: Lane %0d | Expected=%0d Actual=%0d",
                    i, expected_lane, actual_lane
                );
                pass_count = pass_count + 1;
            end
            else begin
                $display(
                    "FAIL: Lane %0d | Expected=%0d Actual=%0d",
                    i, expected_lane, actual_lane
                );
                fail_count = fail_count + 1;
            end
        end

        $display("========================================");
        $display("MEMORY-TO-PE ARRAY TEST REPORT");
        $display("PASS COUNT = %0d", pass_count);
        $display("FAIL COUNT = %0d", fail_count);

        if ((pass_count == 18) && (fail_count == 0))
            $display("MEMORY-TO-PE VERIFICATION: PASS");
        else
            $display("MEMORY-TO-PE VERIFICATION: FAIL");

        $display("========================================");

        $finish;
    end

endmodule