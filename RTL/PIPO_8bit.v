`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 30.11.2026 20:25:44
// Design Name: 
// Module Name: PIPO_8bit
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


module PIPO_8bit(input clk, input parallel_load,
input cs_n, 
input clk_en,
input [7:0]data_in,
output reg [7:0]q

    );
    always @(posedge clk)
    begin
        if(cs_n)
        begin
        q<=8'b0000_0000;
        end
        else if(!cs_n)
        begin
            if(parallel_load && clk_en)
            begin
            q<=data_in;
            end
            else
            begin
            q<=q;
            end
        end
      end            
endmodule
