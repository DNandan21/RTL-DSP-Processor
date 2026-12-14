`timescale 1ns / 1ps

module DSP_TOP #(
    parameter DEPTH = 16,
    parameter ADDR_WIDTH = $clog2(DEPTH)
)(
    input clk,
    input reset,
    input start,
    input [ADDR_WIDTH:0] program_length,

    output [11:0] sum,
    output cout,
    output overflow,
    output busy,
    output done,

    output [ADDR_WIDTH-1:0] pc,
    output [3:0] opcode,
    output [3:0] operand
);

    // Instruction decoder control signals

    wire instr_reset;
    wire mpy_select;
    wire mac_select;
    wire path_select;
    wire logic_select;
    wire add_sub;
    wire [2:0] logic_mode;
    wire [2:0] shift_mode;

    // Execution controller signals

    wire parallel_load;
    wire acc_en;
    wire pc_en;
    wire pc_reset;
    wire alu_reset;

    // Combined reset signals

    wire pc_reset_final;
    wire alu_reset_final;

    assign pc_reset_final = reset | pc_reset;
    assign alu_reset_final = reset | alu_reset;


    // 1. Program Counter

    PROGRAM_COUNTER #(
        .DEPTH(DEPTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) pc_inst (
        .clk(clk),
        .reset(pc_reset_final),
        .pc_en(pc_en),
        .pc(pc)
    );


    // 2. Program Memory

    PROGRAM_MEMORY #(
        .DEPTH(DEPTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) program_memory_inst (
        .address(pc),
        .opcode(opcode)
    );


    // 3. Data Memory

    DATA_MEMORY #(
        .DEPTH(DEPTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) data_memory_inst (
        .address(pc),
        .data(operand)
    );


    // 4. Instruction Decoder

    INSTRUCTION_DECODER decoder_inst (
        .opcode(opcode),
        .instr_reset(instr_reset),
        .mpy_select(mpy_select),
        .mac_select(mac_select),
        .path_select(path_select),
        .logic_select(logic_select),
        .add_sub(add_sub),
        .logic_mode(logic_mode),
        .shift_mode(shift_mode)
    );


    // 5. Execution Controller

    EXECUTION_CONTROLLER #(
        .DEPTH(DEPTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) controller_inst (
        .clk(clk),
        .reset(reset),
        .start(start),
        .instr_reset(instr_reset),
        .pc(pc),
        .program_length(program_length),

        .parallel_load(parallel_load),
        .acc_en(acc_en),
        .pc_en(pc_en),
        .pc_reset(pc_reset),
        .alu_reset(alu_reset),
        .busy(busy),
        .done(done)
    );


    // 6. ALU, Multiplier, MAC and Accumulator

    ALU_4bit alu_inst (
        .clk(clk),
        .reset(alu_reset_final),
        .parallel_load(parallel_load),
        .acc_en(acc_en),
        .add_sub(add_sub),
        .path_select(path_select),
        .shift_mode(shift_mode),
        .serial_left(1'b0),       // Logical left shift
        .serial_right(1'b0),      // Logical right shift
        .logic_select(logic_select),
        .logic_mode(logic_mode),
        .Din(operand),
        .mpy_select(mpy_select),
        .mac_select(mac_select),

        .overflow(overflow),
        .sum(sum),
        .cout(cout)
    );

endmodule