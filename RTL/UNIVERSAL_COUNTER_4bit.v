`timescale 1ns / 1ps

module UNIVERSAL_COUNTER_4bit(
    input clk,
    input clk_en,
    input reset,
    input load,
    input up_down,
    input [3:0] parallel_in,
    output reg [3:0] count
);

reg [3:0] max_count;

always @(posedge clk)
begin
    if(reset)
    begin
        max_count <= 4'd15;
        count <= 4'd0;
    end
    else if(clk_en)
    begin
        if(load)
        begin
            max_count <= parallel_in;

            if(up_down)
                count <= 4'd0;
            else
                count <= parallel_in;
        end
        else if(up_down)
        begin
            if(count == max_count)
                count <= 4'd0;
            else
                count <= count + 4'd1;
        end
        else
        begin
            if(count == 4'd0)
                count <= max_count;
            else
                count <= count - 4'd1;
        end
    end
end

endmodule