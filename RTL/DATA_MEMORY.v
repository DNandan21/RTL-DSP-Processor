`timescale 1ns / 1ps

module DATA_MEMORY #(
    parameter DEPTH = 16,                // Number of locations
    parameter ADDR_WIDTH = $clog2(DEPTH) // Address width
)(
    input [ADDR_WIDTH-1:0] address,      // Address from PC
    output [3:0] data                    // Operand for ALU
);

    reg [3:0] memory [0:DEPTH-1];        // Data ROM
    integer i;                          // Loop variable

    initial
    begin
        for(i = 0; i < DEPTH; i = i + 1)
            memory[i] = 4'b0000;         // Default initialization

        memory[0]  = 4'd0;              // RESET: Unused
        memory[1]  = 4'd10;             // ADD operand
        memory[2]  = 4'd3;              // SUB operand
        memory[3]  = 4'd4;              // MPY operand
        memory[4]  = 4'd2;              // MAC operand
        memory[5]  = 4'd15;             // AND operand
        memory[6]  = 4'd5;              // OR operand
        memory[7]  = 4'd3;              // XOR operand
        memory[8]  = 4'd6;              // NAND operand
        memory[9]  = 4'd9;              // XNOR operand
        memory[10] = 4'd7;              // NOR operand
        memory[11] = 4'd5;              // NOT operand
        memory[12] = 4'd0;              // SR: Unused
        memory[13] = 4'd0;              // SL: Unused
        memory[14] = 4'd0;              // RR: Unused
        memory[15] = 4'd0;              // RL: Unused
    end

    assign data = memory[address];      // Asynchronous read

endmodule