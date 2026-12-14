`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01.12.2026 19:19:06
// Design Name: 
// Module Name: PROGRAMMABLE_UP_COUNTER_4bit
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


module PROGRAMMABLE_UP_COUNTER_4bit( input clk,
 input reset, 
 input clk_en, 
 input load, 
input [3:0]parallel_in,
output reg [3:0] count
    );
    reg [3:0]max_count;
 always@(posedge clk)
 begin
    if(reset)
        begin
        count<=4'b0000;
        max_count<=4'b1111;
        end
     else if(clk_en&&!reset)
        begin
        count<=count;
        if(load)
            begin
            max_count<=parallel_in;
            count<=4'd0;
            end
         else if(count==max_count)
            begin
            count<=0;
            end
         else
            begin
            count<=count+1;
            end
         end
end                              
endmodule
