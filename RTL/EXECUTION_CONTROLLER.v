`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08.12.2026 12:14:37
// Design Name: 
// Module Name: EXECUTION_CONTROLLER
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



module EXECUTION_CONTROLLER #(
    parameter DEPTH = 16,                 // Memory depth
    parameter ADDR_WIDTH = $clog2(DEPTH)  // PC width
)(
    input clk,                           // System clock
    input reset,                         // External reset
    input start,                         // Start execution
    input instr_reset,                   // Decoded RESET instruction
    input [ADDR_WIDTH-1:0] pc,           // Current PC
    input [ADDR_WIDTH:0] program_length, // Number of instructions

    output reg parallel_load,            // Load operand
    output reg acc_en,                   // Update accumulator
    output reg pc_en,                    // Increment PC
    output reg pc_reset,                 // Reset PC
    output reg alu_reset,                // Reset ALU
    output reg busy,                     // Execution in progress
    output reg done                      // Execution completed
);
    localparam IDLE       = 3'b000; // Wait for start
    localparam FETCH_LOAD = 3'b001; // Load operand
    localparam EXECUTE    = 3'b010; // Execute instruction
    localparam NEXT       = 3'b011; // Update PC
    localparam DONE       = 3'b100; // Program completed

    reg [2:0] state;               // Current state
    reg [2:0] next_state;          // Next state
    
    always @(posedge clk)
    begin
    if(reset)
        state <= IDLE;         // Initial state
    else
        state <= next_state;   // State transition
    end
    wire last_instruction;

    assign last_instruction =
                              ({1'b0, pc} + 1'b1 == program_length);
    always@(*)
    begin
        next_state=state;
        case(state)
        IDLE:begin
             if(start&&program_length!=0&&program_length<=DEPTH)
             begin
                next_state=FETCH_LOAD;
             end
             else
             begin
                next_state=IDLE;
             end
             end
        FETCH_LOAD:begin
                    next_state=EXECUTE;  
                    end
        EXECUTE:begin
                next_state=NEXT;
                end
        NEXT:begin
             if(!last_instruction)
             begin
                next_state=FETCH_LOAD;
             end
             else
             begin
                    next_state= DONE;
              end
            end
        DONE:begin
             if(!start)
             begin
                next_state=IDLE;
             end
             else next_state=DONE;
             end
     default: begin
                  next_state = IDLE; // Recover from invalid state
              end    
        endcase
        end                                                                  
                              
    always@(*)
    begin
    parallel_load=1'b0;
    acc_en=1'b0;
    pc_en=1'b0;
    pc_reset=1'b0;
    alu_reset=1'b0;
    busy=1'b0;
    done=1'b0;
    case(state)
    IDLE:begin //idle
           pc_reset=1'b1;
           end
    FETCH_LOAD:begin //fetch load
           parallel_load=1'b1;
           busy=1'b1;
           end
    EXECUTE:begin //execute
           busy=1'b1;
           if(instr_reset)begin
                alu_reset=1'b1;
           end     
           else begin
           acc_en=1'b1;  
           end   
           end
    NEXT :begin //next
           busy=1'b1;
           if(!last_instruction)
           begin
            pc_en=1'b1;
            end
           else
           begin
            pc_en=1'b0;
           end
           
           end
    DONE :begin //done
            done=1'b1;
           end   
    default:begin
            end
    endcase
    end                                          
endmodule
