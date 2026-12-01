module decoder2to4(
    input A,
    input B,
    output [3:0] Y
);
    wire w1, w2;

    not (w1, A);
    not (w2, B);

    and (Y[0], w1, w2);
    and (Y[1], w1, B);
    and (Y[2], A, w2);
    and (Y[3], A, B);

endmodule