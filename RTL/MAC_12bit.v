`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08.12.2026 11:15:17
// Design Name: 
// Module Name: MAC_12bit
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


module MAC_12bit(input [11:0]accumulator , input [15:0]product,output [16:0] mac_result

    );
    wire [16:0]accumulator_extended;
    wire [16:0]product_extended;
    assign accumulator_extended={5'b0,accumulator};
    assign product_extended={1'b0,product};
    assign mac_result=accumulator_extended+product_extended;
endmodule
