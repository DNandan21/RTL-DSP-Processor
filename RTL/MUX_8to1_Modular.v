`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 30.11.2026 19:21:42
// Design Name: 
// Module Name: MUX_8to1_Modular
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module MUX_8to1_Modular(input s0, s1, s2,
    input [7:0] data_in,
    output y
 );
 wire r1,r2;
 
 MUX_4to1_AOI mux1(.s0(s0),.s1(s1),.data_in(data_in[3:0]),.y(r1));
 MUX_4to1_AOI mux2(.s0(s0),.s1(s1),.data_in(data_in[7:4]),.y(r2));
 MUX_2to1 mux3(.s(s2),.d0(r1),.d1(r2),.y(y));
 
endmodule
