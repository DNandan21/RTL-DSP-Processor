`timescale 1ns / 1ps

module FULL_ADDER_1bit(
    input A,
    input B,
    input cin,
    output sum,
    output cout
);

assign sum = A ^ B ^ cin;
assign cout = (A & B) | (B & cin) | (A & cin);

endmodule