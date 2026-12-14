`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08.12.2026 11:45:55
// Design Name: 
// Module Name: INSTRUCTION_DECODER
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



module INSTRUCTION_DECODER(
    input [3:0] opcode,          // Instruction opcode
    output reg instr_reset,      // 1 = RESET instruction
    output reg mpy_select,       // 0 = ALU, 1 = MPY/MAC
    output reg mac_select,       // 0 = MPY, 1 = MAC
    output reg path_select,      // 0 = Arith/Logic, 1 = Shift
    output reg logic_select,     // 0 = Arithmetic, 1 = Logic
    output reg add_sub,          // 0 = ADD, 1 = SUB
    output reg [2:0] logic_mode, // Logical operation
    output reg [2:0] shift_mode  // Shift/Rotate operation
);
always @(*)
begin
    instr_reset = 1'b0;
    mpy_select = 1'b0;
    mac_select = 1'b0;
    path_select = 1'b0;
    logic_select = 1'b0;
    add_sub = 1'b0;
    logic_mode = 3'b000;
    shift_mode = 3'b000;
    case(opcode)
    4'b0000:begin //reset
            instr_reset=1;
            end
    4'b0001:begin //add
            end
    4'b0010:begin //sub
            add_sub=1;
            end
    4'b0011:begin //mpy
            mpy_select=1;
            end
    4'b0100:begin //mac
            mpy_select=1;
            mac_select=1;
            end
    4'b0101:begin //and
            logic_select=1;
            logic_mode=3'b000;
            end
    4'b0110:begin //or
            logic_select=1;
             logic_mode=3'b001;
            end
    4'b0111:begin //xor
            logic_select=1;
             logic_mode=3'b010;
            end
    4'b1000:begin //nand
            logic_select=1;
             logic_mode=3'b100;
            end
    4'b1001:begin //xnor
             logic_select=1;
              logic_mode=3'b011;
            end
    4'b1010:begin //nor
             logic_select=1;
              logic_mode=3'b101;
            end
    4'b1011:begin //not
             logic_select=1;
              logic_mode=3'b110;
            end
    4'b1100:begin //shiftright
            path_select=1;
            shift_mode=3'b001;
            end
    4'b1101:begin //shiftleft
            path_select=1;
            shift_mode=3'b010;
            end
    4'b1110:begin //rotateright
            path_select=1;
            shift_mode=3'b100;
            end
    4'b1111:begin //rotateleft
            path_select=1;
            shift_mode=3'b101;
            end
    default:begin
            instr_reset = 1'b0;
            mpy_select = 1'b0;
            mac_select = 1'b0;
            path_select = 1'b0;
            logic_select = 1'b0;
            add_sub = 1'b0;
            logic_mode = 3'b000;
            shift_mode = 3'b000;
            end   
   endcase
 end                  
    
endmodule
