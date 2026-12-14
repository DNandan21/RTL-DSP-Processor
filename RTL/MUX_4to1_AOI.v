`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 30.11.2026 18:42:07
// Design Name: 
// Module Name: MUX_4to1_AOI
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


module MUX_4to1_AOI(input s0,s1,input [3:0]data_in ,output y);
assign y=(~s0&~s1&data_in[0])|(s0&~s1&data_in[1])|(~s0&s1&data_in[2])|(s0&s1&data_in[3]);
endmodule
