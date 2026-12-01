`timescale 1ns / 1ps

module tb_activation_buffer_128;

    reg clk;
    reg reset;

    reg write_en;
    reg [3:0] write_addr;
    reg [127:0] write_data;

    reg read_en;
    reg [3:0] read_addr;

    wire [127:0] read_data;
    wire read_valid;

    integer pass_count;
    integer fail_count;

    // Device under test
    activation_buffer_128 #(
        .ADDR_WIDTH(4)
    ) DUT (
        .clk(clk),
        .reset(reset),

        .write_en(write_en),
        .write_addr(write_addr),
        .write_data(write_data),

        .read_en(read_en),
        .read_addr(read_addr),
        .read_data(read_data),
        .read_valid(read_valid)
    );

    // 100 MHz simulation clock: 10 ns period
    initial clk = 1'b0;
    always #5 clk = ~clk;

    // Write one 128-bit word
    task write_word;
        input [3:0] addr;
        input [127:0] value;
        begin
            @(negedge clk);
            write_en   = 1'b1;
            write_addr = addr;
            write_data = value;

            @(posedge clk);
            #1;

            @(negedge clk);
            write_en = 1'b0;
        end
    endtask

    // Read one word and compare against expected data
    task read_and_check;
        input [3:0] addr;
        input [127:0] expected;
        input [8*32-1:0] test_name;
        begin
            @(negedge clk);
            read_en   = 1'b1;
            read_addr = addr;

            @(posedge clk);
            #1;

            if ((read_valid === 1'b1) &&
                (read_data === expected)) begin
                $display(
                    "PASS: %0s | Expected=%032h Actual=%032h",
                    test_name, expected, read_data
                );
                pass_count = pass_count + 1;
            end
            else begin
                $display(
                    "FAIL: %0s | Expected=%032h Actual=%032h Valid=%b",
                    test_name, expected, read_data, read_valid
                );
                fail_count = fail_count + 1;
            end

            @(negedge clk);
            read_en = 1'b0;
        end
    endtask

    initial begin
        reset      = 1'b0;
        write_en   = 1'b0;
        write_addr = 4'd0;
        write_data = 128'd0;
        read_en    = 1'b0;
        read_addr  = 4'd0;

        pass_count = 0;
        fail_count = 0;

        $display("========================================");
        $display("128-BIT ACTIVATION BUFFER TEST STARTED");
        $display("========================================");

        // Test 1: Reset read interface
        @(negedge clk);
        reset = 1'b1;

        @(posedge clk);
        #1;

        if ((read_data === 128'd0) &&
            (read_valid === 1'b0)) begin
            $display("PASS: Reset read interface");
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: Reset read interface");
            fail_count = fail_count + 1;
        end

        @(negedge clk);
        reset = 1'b0;

        // Write four distinct 128-bit patterns
        write_word(
            4'd0,
            128'h000102030405060708090A0B0C0D0E0F
        );

        write_word(
            4'd3,
            128'hFFEEDDCCBBAA99887766554433221100
        );

        write_word(
            4'd7,
            128'h808182838485868788898A8B8C8D8E8F
        );

        write_word(
            4'd15,
            128'h7F6E5D4C3B2A1908F1E2D3C4B5A69788
        );

        // Tests 2-5: Read back all four words
        read_and_check(
            4'd0,
            128'h000102030405060708090A0B0C0D0E0F,
            "Address 0"
        );

        read_and_check(
            4'd3,
            128'hFFEEDDCCBBAA99887766554433221100,
            "Address 3"
        );

        read_and_check(
            4'd7,
            128'h808182838485868788898A8B8C8D8E8F,
            "Address 7"
        );

        read_and_check(
            4'd15,
            128'h7F6E5D4C3B2A1908F1E2D3C4B5A69788,
            "Address 15"
        );

        // Test 6: read_valid must deassert without a read request
        @(posedge clk);
        #1;

        if (read_valid === 1'b0) begin
            $display("PASS: Read valid deasserts");
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: Read valid did not deassert");
            fail_count = fail_count + 1;
        end

        $display("========================================");
        $display("128-BIT ACTIVATION BUFFER TEST REPORT");
        $display("PASS COUNT = %0d", pass_count);
        $display("FAIL COUNT = %0d", fail_count);

        if ((pass_count == 6) && (fail_count == 0))
            $display("ACTIVATION BUFFER 128 VERIFICATION: PASS");
        else
            $display("ACTIVATION BUFFER 128 VERIFICATION: FAIL");

        $display("========================================");

        $finish;
    end

endmodule