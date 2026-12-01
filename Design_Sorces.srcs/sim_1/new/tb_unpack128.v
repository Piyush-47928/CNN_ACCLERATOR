`timescale 1ns / 1ps

module tb_unpack128( );
    reg [7:0] lane0;
    reg [7:0] lane1;
    reg [7:0] lane2;
    reg [7:0] lane3;
    reg [7:0] lane4;
    reg [7:0] lane5;
    reg [7:0] lane6;
    reg [7:0] lane7;
    reg [7:0] lane8;
    reg [7:0] lane9;
    reg [7:0] lane10;
    reg [7:0] lane11;
    reg [7:0] lane12;
    reg [7:0] lane13;
    reg [7:0] lane14;
    reg [7:0] lane15;

    // Packed 128-bit data
    wire [127:0] packed_data;

    // Unpacked outputs
    wire [7:0] unpacked_lane0;
    wire [7:0] unpacked_lane1;
    wire [7:0] unpacked_lane2;
    wire [7:0] unpacked_lane3;
    wire [7:0] unpacked_lane4;
    wire [7:0] unpacked_lane5;
    wire [7:0] unpacked_lane6;
    wire [7:0] unpacked_lane7;
    wire [7:0] unpacked_lane8;
    wire [7:0] unpacked_lane9;
    wire [7:0] unpacked_lane10;
    wire [7:0] unpacked_lane11;
    wire [7:0] unpacked_lane12;
    wire [7:0] unpacked_lane13;
    wire [7:0] unpacked_lane14;
    wire [7:0] unpacked_lane15;


    // ------------------------------------------------
    // PACK MODULE
    // ------------------------------------------------

    pack128 PACK (
        .lane0(lane0),
        .lane1(lane1),
        .lane2(lane2),
        .lane3(lane3),
        .lane4(lane4),
        .lane5(lane5),
        .lane6(lane6),
        .lane7(lane7),
        .lane8(lane8),
        .lane9(lane9),
        .lane10(lane10),
        .lane11(lane11),
        .lane12(lane12),
        .lane13(lane13),
        .lane14(lane14),
        .lane15(lane15),
        .packed_data(packed_data)
    );


    // ------------------------------------------------
    // UNPACK MODULE
    // ------------------------------------------------

    unpack128 UNPACK (
        .packed_data(packed_data),

        .lane0(unpacked_lane0),
        .lane1(unpacked_lane1),
        .lane2(unpacked_lane2),
        .lane3(unpacked_lane3),
        .lane4(unpacked_lane4),
        .lane5(unpacked_lane5),
        .lane6(unpacked_lane6),
        .lane7(unpacked_lane7),
        .lane8(unpacked_lane8),
        .lane9(unpacked_lane9),
        .lane10(unpacked_lane10),
        .lane11(unpacked_lane11),
        .lane12(unpacked_lane12),
        .lane13(unpacked_lane13),
        .lane14(unpacked_lane14),
        .lane15(unpacked_lane15)
    );


    // ------------------------------------------------
    // TESTS
    // ------------------------------------------------

    initial begin

        // Initial values
        lane0  = 1;
        lane1  = 2;
        lane2  = 3;
        lane3  = 4;
        lane4  = 5;
        lane5  = 6;
        lane6  = 7;
        lane7  = 8;
        lane8  = 9;
        lane9  = 10;
        lane10 = 11;
        lane11 = 12;
        lane12 = 13;
        lane13 = 14;
        lane14 = 15;
        lane15 = 16;

        #10;

        // Test 1
        if (
            lane0  == unpacked_lane0  &&
            lane1  == unpacked_lane1  &&
            lane2  == unpacked_lane2  &&
            lane3  == unpacked_lane3  &&
            lane4  == unpacked_lane4  &&
            lane5  == unpacked_lane5  &&
            lane6  == unpacked_lane6  &&
            lane7  == unpacked_lane7  &&
            lane8  == unpacked_lane8  &&
            lane9  == unpacked_lane9  &&
            lane10 == unpacked_lane10 &&
            lane11 == unpacked_lane11 &&
            lane12 == unpacked_lane12 &&
            lane13 == unpacked_lane13 &&
            lane14 == unpacked_lane14 &&
            lane15 == unpacked_lane15
        )
            $display("TEST 1 PASS: Positive values preserved");
        else
            $display("TEST 1 FAIL");


        // ------------------------------------------------
        // TEST 2: Signed / boundary values
        // ------------------------------------------------

        lane0  = -1;
        lane1  = -2;
        lane2  = -3;
        lane3  = 127;
        lane4  = -128;
        lane5  = 10;
        lane6  = -10;
        lane7  = 20;
        lane8  = -20;
        lane9  = 30;
        lane10 = -30;
        lane11 = 40;
        lane12 = -40;
        lane13 = 50;
        lane14 = -50;
        lane15 = 60;

        #10;

        if (
            lane0  == unpacked_lane0  &&
            lane1  == unpacked_lane1  &&
            lane2  == unpacked_lane2  &&
            lane3  == unpacked_lane3  &&
            lane4  == unpacked_lane4  &&
            lane5  == unpacked_lane5  &&
            lane6  == unpacked_lane6  &&
            lane7  == unpacked_lane7  &&
            lane8  == unpacked_lane8  &&
            lane9  == unpacked_lane9  &&
            lane10 == unpacked_lane10 &&
            lane11 == unpacked_lane11 &&
            lane12 == unpacked_lane12 &&
            lane13 == unpacked_lane13 &&
            lane14 == unpacked_lane14 &&
            lane15 == unpacked_lane15
        )
            $display("TEST 2 PASS: Signed values preserved");
        else
            $display("TEST 2 FAIL");


        // ------------------------------------------------
        // Display packed word
        // ------------------------------------------------

        $display("================================");
        $display("Packed Data = %h", packed_data);
        $display("================================");

        $display("PACK / UNPACK TEST COMPLETE");

        $finish;

    end

endmodule
