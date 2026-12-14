`timescale 1ns / 1ps

module RIPPLE_CARRY_ADDER_4bit(
    input [3:0] A,
    input [3:0] B,
    input cin,
    output [3:0] sum,
    output cout
);

wire c1, c2, c3;

FULL_ADDER_1bit FA0(
    .A(A[0]),
    .B(B[0]),
    .cin(cin),
    .sum(sum[0]),
    .cout(c1)
);

FULL_ADDER_1bit FA1(
    .A(A[1]),
    .B(B[1]),
    .cin(c1),
    .sum(sum[1]),
    .cout(c2)
);

FULL_ADDER_1bit FA2(
    .A(A[2]),
    .B(B[2]),
    .cin(c2),
    .sum(sum[2]),
    .cout(c3)
);

FULL_ADDER_1bit FA3(
    .A(A[3]),
    .B(B[3]),
    .cin(c3),
    .sum(sum[3]),
    .cout(cout)
);

endmodule