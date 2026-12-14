`timescale 1ns / 1ps

module MUX_4to1_NAND(
    input s0, s1,
    input [3:0] data_in,
    output y
);

wire ns0, ns1;
wire w0, w1, w2, w3;

// Inverted select signals
nand (ns0, s0, s0);
nand (ns1, s1, s1);

// First stage NAND gates
nand (w0, ns0, ns1, data_in[0]);
nand (w1, s0,  ns1, data_in[1]);
nand (w2, ns0, s1,  data_in[2]);
nand (w3, s0,  s1,  data_in[3]);

// Final stage NAND gate
nand (y, w0, w1, w2, w3);

endmodule