`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 30.11.2026 19:36:20
// Design Name: 
// Module Name: DEMUX_1to4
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


module DEMUX_1to4(input data_in , input s0,s1,output [3:0]out

    );
    assign out[0] = (~s0&~s1&data_in);
    assign out[1] = (s0&~s1&data_in);
    assign out[2] = (~s0&s1&data_in);
    assign out[3] = (s0&s1&data_in);
endmodule
