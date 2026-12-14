`timescale 1ns / 1ps

module MUX_8to1_NAND(
    input s0, s1, s2,
    input [7:0] data_in,
    output y
);

wire ns0, ns1, ns2;
wire [7:0] w;

nand (ns0, s0, s0);
nand (ns1, s1, s1);
nand (ns2, s2, s2);

nand (w[0], ns2, ns1, ns0, data_in[0]);
nand (w[1], ns2, ns1, s0,  data_in[1]);
nand (w[2], ns2, s1,  ns0, data_in[2]);
nand (w[3], ns2, s1,  s0,  data_in[3]);
nand (w[4], s2,  ns1, ns0, data_in[4]);
nand (w[5], s2,  ns1, s0,  data_in[5]);
nand (w[6], s2,  s1,  ns0, data_in[6]);
nand (w[7], s2,  s1,  s0,  data_in[7]);

nand (y, w[0], w[1], w[2], w[3],
         w[4], w[5], w[6], w[7]);

endmodule