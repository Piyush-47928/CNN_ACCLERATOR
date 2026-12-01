`timescale 1ns / 1ps

module pack128(
    input wire [7:0] lane0,
    input wire [7:0] lane1,
    input wire [7:0] lane2,
    input wire [7:0] lane3,
    input wire [7:0] lane4,
    input wire [7:0] lane5,
    input wire [7:0] lane6,
    input wire [7:0] lane7,
    input wire [7:0] lane8,
    input wire [7:0] lane9,
    input wire [7:0] lane10,
    input wire [7:0] lane11,
    input wire [7:0] lane12,
    input wire [7:0] lane13,
    input wire [7:0] lane14,
    input wire [7:0] lane15,
    output wire [127:0] packed_data
    );
    assign packed_data[7:0]       = lane0;
    assign packed_data[15:8]      = lane1;
    assign packed_data[23:16]     = lane2;
    assign packed_data[31:24]     = lane3;
    assign packed_data[39:32]     = lane4;
    assign packed_data[47:40]     = lane5;
    assign packed_data[55:48]     = lane6;
    assign packed_data[63:56]     = lane7;
    assign packed_data[71:64]     = lane8;
    assign packed_data[79:72]     = lane9;
    assign packed_data[87:80]     = lane10;
    assign packed_data[95:88]     = lane11;
    assign packed_data[103:96]    = lane12;
    assign packed_data[111:104]   = lane13;
    assign packed_data[119:112]   = lane14;
    assign packed_data[127:120]   = lane15;

endmodule
