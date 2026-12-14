`timescale 1ns / 1ps

module PROGRAM_MEMORY #(
    parameter DEPTH = 16,                // Number of locations
    parameter ADDR_WIDTH = $clog2(DEPTH) // Address width
)(
    input [ADDR_WIDTH-1:0] address,      // Address from PC
    output [3:0] opcode                  // Instruction opcode
);

    reg [3:0] memory [0:DEPTH-1];        // Program ROM
    integer i;                          // Loop variable

    initial
    begin
        for(i = 0; i < DEPTH; i = i + 1)
            memory[i] = 4'b0000;         // Default initialization

        memory[0]  = 4'b0000;           // RESET
        memory[1]  = 4'b0001;           // ADD
        memory[2]  = 4'b0010;           // SUB
        memory[3]  = 4'b0011;           // MPY
        memory[4]  = 4'b0100;           // MAC
        memory[5]  = 4'b0101;           // AND
        memory[6]  = 4'b0110;           // OR
        memory[7]  = 4'b0111;           // XOR
        memory[8]  = 4'b1000;           // NAND
        memory[9]  = 4'b1001;           // XNOR
        memory[10] = 4'b1010;           // NOR
        memory[11] = 4'b1011;           // NOT
        memory[12] = 4'b1100;           // Shift right
        memory[13] = 4'b1101;           // Shift left
        memory[14] = 4'b1110;           // Rotate right
        memory[15] = 4'b1111;           // Rotate left
    end

    assign opcode = memory[address];    // Asynchronous read

endmodule