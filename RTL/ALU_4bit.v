`timescale 1ns / 1ps

module ALU_4bit(
    input clk,                   // System clock
    input reset,                 // Active-high synchronous reset
    input parallel_load,         // 1 = Load input register
    input acc_en,                // 1 = Update accumulator
    input add_sub,               // 0 = ADD, 1 = SUB
    input path_select,           // 0 = Arithmetic/Logic, 1 = Shift/Rotate
    input [2:0] shift_mode,      // Shift/Rotate operation selection
    input serial_left,           // Serial input for left shift
    input serial_right,          // Serial input for right shift
    input logic_select,          // 0 = Arithmetic, 1 = Logical
    input [2:0] logic_mode,      // Logical operation selection
    input [3:0] Din,             // 4-bit input operand
    input mpy_select,            // 0 = ALU, 1 = MPY/MAC
    input mac_select,            // 0 = MPY, 1 = MAC
    output reg overflow,         // Overflow/Underflow flag
    output [11:0] sum,           // Accumulator output
    output reg cout              // Carry/No-borrow/Shifted-out bit
);

    reg [3:0] data_register;     // Input storage register
    reg [11:0] accumulator;      // Common accumulator

    reg [3:0] arithmetic_data;   // Arithmetic input
    reg [3:0] logical_data;      // Logical input
    reg [3:0] shift_data;        // Shift path input

    reg [11:0] arithmetic_feedback; // Feedback to arithmetic unit
    reg [11:0] logical_feedback;    // Feedback to logical unit
    reg [11:0] logical_result;      // Logical unit output

    wire [11:0] adderA;          // First adder operand
    wire [11:0] adderB;          // Second adder operand
    wire [11:0] adder_sum;       // Adder/Subtractor result
    wire adder_cout;             // Final carry output
    wire carry1, carry2;         // Intermediate CLA carries

    wire [11:0] selected_result; // Arithmetic/Logical MUX output
    wire [11:0] logical_operand; // Extended logical input

    reg [3:0] alu_data;          // Input to normal ALU
    reg [3:0] multiplier_data;   // Input to multiplier

    reg [11:0] alu_feedback;        // Feedback to normal ALU
    reg [11:0] multiplier_feedback; // Feedback to multiplier

    wire [15:0] product;         // Multiplication result
    wire [16:0] mac_result;      // MAC intermediate result
    wire [16:0] mpy_mac_result;  // Selected MPY/MAC result

    assign logical_operand = {8'b0, logical_data}; // Zero extension


    // BLOCK 1: Main input and feedback DEMUX

    always @(*)
    begin
        if(mpy_select)           // 1 = Multiplier/MAC path
        begin
            alu_data = 4'b0;                     // Disable ALU input
            multiplier_data = data_register;     // Enable multiplier input
            multiplier_feedback = accumulator;   // Feedback to multiplier
            alu_feedback = 12'b0;                // Disable ALU feedback
        end
        else                     // 0 = Normal ALU path
        begin
            alu_data = data_register;            // Enable ALU input
            multiplier_data = 4'b0;              // Disable multiplier input
            multiplier_feedback = 12'b0;         // Disable multiplier feedback
            alu_feedback = accumulator;          // Feedback to ALU
        end
    end


    // BLOCK 2: Arithmetic/Logical/Shift input DEMUX

    always @(*)
    begin
        if(!path_select)         // 0 = Arithmetic/Logical path
        begin
            shift_data = 4'b0;   // Disable shift input

            if(logic_select)     // 1 = Logical operation
            begin
                logical_data = alu_data;         // Enable logical input
                arithmetic_data = 4'b0;          // Disable arithmetic input
            end
            else                 // 0 = Arithmetic operation
            begin
                logical_data = 4'b0;             // Disable logical input
                arithmetic_data = alu_data;      // Enable arithmetic input
            end
        end
        else                     // 1 = Shift/Rotate path
        begin
            shift_data = alu_data;               // Enable shift input
            arithmetic_data = 4'b0;              // Disable arithmetic input
            logical_data = 4'b0;                 // Disable logical input
        end
    end


    // BLOCK 3: Arithmetic/Logical feedback DEMUX

    always @(*)
    begin
        if(logic_select)         // 1 = Logical feedback
        begin
            arithmetic_feedback = 12'b0;         // Disable arithmetic feedback
            logical_feedback = alu_feedback;     // Enable logical feedback
        end
        else                     // 0 = Arithmetic feedback
        begin
            logical_feedback = 12'b0;            // Disable logical feedback
            arithmetic_feedback = alu_feedback;  // Enable arithmetic feedback
        end
    end


    // BLOCK 4: 12-bit logical unit

    always @(*)
    begin
        case(logic_mode)
            3'b000: logical_result = logical_feedback & logical_operand;    // AND
            3'b001: logical_result = logical_feedback | logical_operand;    // OR
            3'b010: logical_result = logical_feedback ^ logical_operand;    // XOR
            3'b011: logical_result = ~(logical_feedback ^ logical_operand); // XNOR
            3'b100: logical_result = ~(logical_feedback & logical_operand); // NAND
            3'b101: logical_result = ~(logical_feedback | logical_operand); // NOR
            3'b110: logical_result = {8'b0, ~logical_data};                 // 4-bit NOT
            default: logical_result = 12'b0;                               // Reserved
        endcase
    end


    // BLOCK 5: 12-bit adder/subtractor

    assign adderA = arithmetic_feedback;                   // Operand A = ACC
    assign adderB = {8'b0, arithmetic_data} ^ {12{add_sub}}; // 0 = B, 1 = ~B


    CARRY_LOOKAHEAD_ADDER_4bit adder1( // Lower 4-bit CLA
        .A(adderA[3:0]),              // Lower bits of A
        .B(adderB[3:0]),              // Lower bits of B
        .cin(add_sub),                // 0 = ADD, 1 = SUB
        .sum(adder_sum[3:0]),         // Lower result bits
        .cout(carry1)                 // Carry to CLA 2
    );

    CARRY_LOOKAHEAD_ADDER_4bit adder2( // Middle 4-bit CLA
        .A(adderA[7:4]),              // Middle bits of A
        .B(adderB[7:4]),              // Middle bits of B
        .cin(carry1),                 // Carry from CLA 1
        .sum(adder_sum[7:4]),         // Middle result bits
        .cout(carry2)                 // Carry to CLA 3
    );

    CARRY_LOOKAHEAD_ADDER_4bit adder3( // Upper 4-bit CLA
        .A(adderA[11:8]),             // Upper bits of A
        .B(adderB[11:8]),             // Upper bits of B
        .cin(carry2),                 // Carry from CLA 2
        .sum(adder_sum[11:8]),        // Upper result bits
        .cout(adder_cout)             // Final carry output
    );


    // BLOCK 6: Arithmetic/Logical result MUX

    assign selected_result = logic_select ?
                             logical_result : // 1 = Logical result
                             adder_sum;       // 0 = Arithmetic result


    // BLOCK 7: 12 x 4-bit unsigned multiplier

    MULTIPLIER_12x4 multiplier1(
        .A(multiplier_feedback),     // 12-bit accumulator feedback
        .B(multiplier_data),         // 4-bit input operand
        .product(product)            // 16-bit product
    );


    // BLOCK 8: MAC addition unit

    MAC_12bit mac1(
        .accumulator(multiplier_feedback), // 12-bit ACC feedback
        .product(product),                 // 16-bit product
        .mac_result(mac_result)            // 17-bit product + ACC
    );


    // BLOCK 9: MPY/MAC result MUX

    assign mpy_mac_result = mac_select ?
                            mac_result :      // 1 = MAC result
                            {1'b0, product};  // 0 = MPY result


    // BLOCK 10: Input register and common accumulator

    always @(posedge clk)        // Rising-edge triggered
    begin
        if(reset)                // 1 = Reset registers and flags
        begin
            data_register <= 4'b0;    // Clear input register
            accumulator <= 12'b0;     // Clear accumulator
            cout <= 1'b0;             // Clear carry flag
            overflow <= 1'b0;         // Clear overflow flag
        end
        else                     // 0 = Normal operation
        begin
            if(parallel_load)    // 1 = Load input register
            begin
                data_register <= Din; // Store input operand
            end


            // MPY/MAC path

            if(acc_en && mpy_select)  // Enable multiplier/MAC operation
            begin
                accumulator <= mpy_mac_result[11:0]; // Store lower 12 bits
                overflow <= |mpy_mac_result[16:12];   // Detect overflow
                cout <= 1'b0;                        // Clear carry flag
            end


            // Arithmetic/Logical path

            else if(acc_en && !path_select) // Enable arithmetic/logic
            begin
                accumulator <= selected_result; // Store selected result

                if(!logic_select)       // 0 = Arithmetic operation
                begin
                    cout <= adder_cout; // Carry or no-borrow flag

                    overflow <= add_sub ?
                                ~adder_cout : // SUB: Detect underflow
                                adder_cout;   // ADD: Detect overflow
                end
                else                    // 1 = Logical operation
                begin
                    cout <= 1'b0;       // Clear carry flag
                    overflow <= 1'b0;   // Clear overflow flag
                end
            end


            // Shift/Rotate path

            else if(acc_en && path_select) // Enable shift/rotate
            begin
                case(shift_mode)

                    3'b000:             // Hold
                    begin
                        accumulator <= accumulator; // Retain ACC
                        cout <= cout;               // Retain carry
                        overflow <= overflow;       // Retain overflow
                    end

                    3'b001:             // Shift right
                    begin
                        accumulator <= {serial_right, accumulator[11:1]};
                        cout <= accumulator[0]; // Previous LSB
                        overflow <= 1'b0;       // Clear overflow
                    end

                    3'b010:             // Shift left
                    begin
                        accumulator <= {accumulator[10:0], serial_left};
                        cout <= accumulator[11]; // Previous MSB
                        overflow <= 1'b0;        // Clear overflow
                    end

                    3'b011:             // Parallel load
                    begin
                        accumulator <= {8'b0, shift_data}; // Load operand
                        cout <= 1'b0;                     // Clear carry
                        overflow <= 1'b0;                 // Clear overflow
                    end

                    3'b100:             // Rotate right
                    begin
                        accumulator <= {accumulator[0], accumulator[11:1]};
                        cout <= accumulator[0]; // LSB moves to MSB
                        overflow <= 1'b0;       // Clear overflow
                    end

                    3'b101:             // Rotate left
                    begin
                        accumulator <= {accumulator[10:0], accumulator[11]};
                        cout <= accumulator[11]; // MSB moves to LSB
                        overflow <= 1'b0;        // Clear overflow
                    end

                    default:            // Reserved modes
                    begin
                        accumulator <= accumulator; // Retain ACC
                        cout <= cout;               // Retain carry
                        overflow <= overflow;       // Retain overflow
                    end

                endcase
            end

            // acc_en = 0: Retain accumulator and flags

        end
    end


    // BLOCK 11: Final output

    assign sum = accumulator;    // Output current accumulator value

endmodule