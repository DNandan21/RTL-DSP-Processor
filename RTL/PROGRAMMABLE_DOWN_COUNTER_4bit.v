`timescale 1ns / 1ps

module PROGRAMMABLE_DOWN_COUNTER_4bit(
    input clk,
    input reset,
    input load,
    input clk_en,
    input [3:0] parallel_in,
    output reg [3:0] count
);

reg [3:0] start_count;

always @(posedge clk)
begin
    if(reset)
    begin
        count <= 4'd15;
        start_count <= 4'd15;
    end
    else if(clk_en)
    begin
        if(load)
        begin
            start_count <= parallel_in;
            count <= parallel_in;
        end
        else if(count == 4'd0)
            count <= start_count;
        else
            count <= count - 4'd1;
    end
end

endmodule