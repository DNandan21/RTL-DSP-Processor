`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01.12.2026 19:13:57
// Design Name: 
// Module Name: DOWN_COUNTER_4bit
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


module DOWN_COUNTER_4bit( input clk, input reset, input clk_en, output reg [3:0]count

    );
    always@(posedge clk)
    begin
    if(reset)
        begin
        count<=4'b1111;
        end
     else if(!reset&&clk_en) 
        begin
        count<=count-1;
        end
     end
endmodule
