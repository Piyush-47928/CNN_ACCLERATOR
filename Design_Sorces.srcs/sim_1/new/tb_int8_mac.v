`timescale 1ns / 1ps

module tb_int8_mac;

    reg signed [7:0]  A;
    reg signed [7:0]  B;
    reg signed [31:0] ACC;

    wire signed [31:0] OUT;

    int8_mac DUT (.A(A), .B(B), .ACC(ACC), .OUT(OUT));

    initial begin

        A   = 8'sd5;
        B   = -8'sd3;
        ACC = 32'sd0;

        #10;

        if (OUT == -32'sd15)
            $display("TEST 1 PASS: 5 × (-3) + 0 = %0d", OUT);
        else
            $display("TEST 1 FAIL: Expected -15, Got %0d", OUT);

        A   = -8'sd5;
        B   = 8'sd3;
        ACC = 32'sd0;

        #10;

        if (OUT == -32'sd15)
            $display("TEST 2 PASS: (-5) × 3 + 0 = %0d", OUT);
        else
            $display("TEST 2 FAIL: Expected -15, Got %0d", OUT);

        A   = -8'sd5;
        B   = -8'sd3;
        ACC = 32'sd0;

        #10;

        if (OUT == 32'sd15)
            $display("TEST 3 PASS: (-5) × (-3) + 0 = %0d", OUT);
        else
            $display("TEST 3 FAIL: Expected 15, Got %0d", OUT);

        A   = 8'sd0;
        B   = 8'sd127;
        ACC = 32'sd100;

        #10;

        if (OUT == 32'sd100)
            $display("TEST 4 PASS: 0 × 127 + 100 = %0d", OUT);
        else
            $display("TEST 4 FAIL: Expected 100, Got %0d", OUT);

        A   = 8'sd127;
        B   = 8'sd127;
        ACC = 32'sd0;

        #10;

        if (OUT == 32'sd16129)
            $display("TEST 5 PASS: 127 × 127 = %0d", OUT);
        else
            $display("TEST 5 FAIL: Expected 16129, Got %0d", OUT);

        A   = -8'sd127;
        B   = 8'sd127;
        ACC = 32'sd0;

        #10;

        if (OUT == -32'sd16129)
            $display("TEST 6 PASS: (-127) × 127 = %0d", OUT);
        else
            $display("TEST 6 FAIL: Expected -16129, Got %0d", OUT);

        A   = 8'sd12;
        B   = -8'sd8;
        ACC = 32'sd50;

        #10;

        if (OUT == -32'sd46)
            $display("TEST 7 PASS: 12 × (-8) + 50 = %0d", OUT);
        else
            $display("TEST 7 FAIL: Expected -46, Got %0d", OUT);

        $display("");
        $display("========================================");
        $display("INT8 MAC TESTBENCH COMPLETE");
        $display("========================================");

        $finish;

    end

endmodule