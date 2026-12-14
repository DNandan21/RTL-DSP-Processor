`timescale 1ns / 1ps

module MUX_2to1(
    input s,
    input d0, d1,
    output y
);

assign y = (~s & d0) | (s & d1);

endmodule