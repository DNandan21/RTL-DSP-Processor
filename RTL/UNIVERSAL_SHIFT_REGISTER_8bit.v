`timescale 1ns / 1ps

module UNIVERSAL_SHIFT_REGISTER_8bit(
    input clk,
    input cs_n,
    input clk_en,
    input shiftright_signal,
    input shiftleft_signal,
    input parallel_load,
    input data_in,
    input [7:0] parallel_in,
    output reg [7:0] q,
    output reg data_out
);

always @(posedge clk)
begin
    if(cs_n)
    begin
        q <= 8'b00000000;
        data_out <= 1'b0;
    end
    else if(clk_en)
    begin
        if(parallel_load)
        begin
            q <= parallel_in;
        end
        else if(shiftright_signal && !shiftleft_signal)
        begin
            q <= {data_in,q[7:1]};
            data_out <= q[0];
        end
        else if(shiftleft_signal && !shiftright_signal)
        begin
            q <= {q[6:0],data_in};
            data_out <= q[7];
        end
    end
end

endmodule