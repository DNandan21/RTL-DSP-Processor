`timescale 1ns / 1ps

module SHIFT_RIGHT_8bit(
    input clk,
    input shiftright_signal,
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
    else if(shiftright_signal && clk_en)
    begin
        q <= {data_in,q[7:1]};
        data_out <= q[0];
    end
end

endmodule