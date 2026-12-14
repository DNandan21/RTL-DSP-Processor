`timescale 1ns / 1ps

module MULTIPLIER_12x4(
    input [11:0] A,
    input [3:0] B,
    output [15:0] product
);

    wire [15:0] P0, P1, P2, P3;
    wire [15:0] S1, C1;
    wire [15:0] S2, C2;

    assign P0 = {4'b0, (A & {12{B[0]}})};
    assign P1 = {3'b0, (A & {12{B[1]}}), 1'b0};
    assign P2 = {2'b0, (A & {12{B[2]}}), 2'b0};
    assign P3 = {1'b0, (A & {12{B[3]}}), 3'b0};

    assign S1 = P0 ^ P1 ^ P2;
    assign C1 = ((P0 & P1) | (P1 & P2) | (P0 & P2)) << 1;

    assign S2 = S1 ^ C1 ^ P3;
    assign C2 = ((S1 & C1) | (C1 & P3) | (S1 & P3)) << 1;

    assign product = S2 + C2;

endmodule