`timescale 1ns / 1ps

module PROGRAM_COUNTER #(
    parameter DEPTH = 16,                // Memory depth
    parameter ADDR_WIDTH = $clog2(DEPTH) // Address width
)(
    input clk,                          // System clock
    input reset,                        // Synchronous reset
    input pc_en,                        // Increment enable
    output reg [ADDR_WIDTH-1:0] pc      // Memory address
);

    always @(posedge clk)
    begin
        if(reset)
            pc <= 0;                   // Reset PC
        else if(pc_en)
            pc <= pc + 1'b1;           // Increment PC
    end                                // Otherwise hold PC

endmodule