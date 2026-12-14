`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 30.11.2026 19:42:29
// Design Name: 
// Module Name: DEMUX_1to8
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


module DEMUX_1to8(input data_in, input s0,s1,s2,output [7:0]out

    );
    assign out[0]=(~s2&~s1&~s0&data_in);
    assign out[1]=(~s2&~s1&s0&data_in);
    assign out[2]=(~s2&s1&~s0&data_in);
    assign out[3]=(~s2&s1&s0&data_in);
    assign out[4]=(s2&~s1&~s0&data_in);
    assign out[5]=(s2&~s1&s0&data_in);
    assign out[6]=(s2&s1&~s0&data_in);
    assign out[7]=(s2&s1&s0&data_in);
endmodule
