`timescale 1ns / 1ps

module CSLA_FULL_ADDER(
    input A,
    input B,
    input cin,
    output sum,
    output cout
);

assign sum = A ^ B ^ cin;
assign cout = (A & B) | (B & cin) | (A & cin);

endmodule


module CARRY_SELECT_ADDER_4bit(
    input [3:0] A,
    input [3:0] B,
    input cin,
    output [3:0] sum,
    output cout
);

wire c1, c2;
wire c3_0, c3_1;
wire cout_0, cout_1;

wire [1:0] sum_0, sum_1;

// Lower 2-bit Ripple Carry Adder

CSLA_FULL_ADDER FA0(
    A[0], B[0], cin, sum[0], c1
);

CSLA_FULL_ADDER FA1(
    A[1], B[1], c1, sum[1], c2
);

// Upper 2-bit Adder assuming carry = 0

CSLA_FULL_ADDER FA2(
    A[2], B[2], 1'b0, sum_0[0], c3_0
);

CSLA_FULL_ADDER FA3(
    A[3], B[3], c3_0, sum_0[1], cout_0
);

// Upper 2-bit Adder assuming carry = 1

CSLA_FULL_ADDER FA4(
    A[2], B[2], 1'b1, sum_1[0], c3_1
);

CSLA_FULL_ADDER FA5(
    A[3], B[3], c3_1, sum_1[1], cout_1
);

// Multiplexer selection

assign sum[3:2] = c2 ? sum_1 : sum_0;
assign cout = c2 ? cout_1 : cout_0;

endmodule