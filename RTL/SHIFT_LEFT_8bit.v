`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 30.11.2026 20:01:04
// Design Name: 
// Module Name: SHIFT_LEFT_8bit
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


module SHIFT_LEFT_8bit(
input clk,
input shiftleft_signal,
input cs_n,
input data_in,
input clk_en,
output reg [7:0] q,
output reg data_out

    );
    
 
always @(posedge clk)
begin
    if(cs_n)
    begin
        q <= 8'b0000_0000;
        data_out <= 1'b0;
    end
    else if(shiftleft_signal && clk_en)
    begin
        q <= {q[6:0],data_in};
        data_out <= q[7];
    end
end

endmodule
