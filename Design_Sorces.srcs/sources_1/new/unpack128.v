`timescale 1ns / 1ps

module unpack128(
    input wire [127:0] packed_data,
    output wire [7:0] lane0,
    output wire [7:0] lane1,
    output wire [7:0] lane2,
    output wire [7:0] lane3,
    output wire [7:0] lane4,
    output wire [7:0] lane5,
    output wire [7:0] lane6,
    output wire [7:0] lane7,
    output wire [7:0] lane8,
    output wire [7:0] lane9,
    output wire [7:0] lane10,
    output wire [7:0] lane11,
    output wire [7:0] lane12,
    output wire [7:0] lane13,
    output wire [7:0] lane14,
    output wire [7:0] lane15
);

    assign lane0  = packed_data[7:0];
    assign lane1  = packed_data[15:8];
    assign lane2  = packed_data[23:16];
    assign lane3  = packed_data[31:24];
    assign lane4  = packed_data[39:32];
    assign lane5  = packed_data[47:40];
    assign lane6  = packed_data[55:48];
    assign lane7  = packed_data[63:56];
    assign lane8  = packed_data[71:64];
    assign lane9  = packed_data[79:72];
    assign lane10 = packed_data[87:80];
    assign lane11 = packed_data[95:88];
    assign lane12 = packed_data[103:96];
    assign lane13 = packed_data[111:104];
    assign lane14 = packed_data[119:112];
    assign lane15 = packed_data[127:120];

endmodule