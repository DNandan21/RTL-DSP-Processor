`timescale 1ns / 1ps

module tb_BIT_PLANE_EXTRACTION #(
    parameter WIDTH = 512,
    parameter HEIGHT = 512,
    parameter TOTAL_PIXELS = WIDTH * HEIGHT,
    parameter BIT_PLANE = 3,
    parameter INSTR_PER_PIXEL = 3 + BIT_PLANE,
    parameter TOTAL_INSTRUCTIONS = TOTAL_PIXELS * INSTR_PER_PIXEL,
    parameter DEPTH = 2**$clog2(TOTAL_INSTRUCTIONS),
    parameter ADDR_WIDTH = $clog2(DEPTH),
    parameter DATA_WIDTH = 4,
    parameter MASK = 2**BIT_PLANE
);

    // DSP input signals
    reg clk, reset, start;
    reg [ADDR_WIDTH:0] program_length;

    // DSP output signals
    wire [11:0] sum;
    wire cout, overflow, busy, done;
    wire [ADDR_WIDTH-1:0] pc;
    wire [3:0] opcode, operand;

    // Testbench internal signals
    reg [DATA_WIDTH-1:0] input_pixels [0:TOTAL_PIXELS-1];
    reg [3:0] output_pixel;
    reg [11:0] expected_result;

    integer i, j, file_handle, pixel_count, errors;

    // Instantiate DSP with increased memory depth
    DSP_TOP #(
        .DEPTH(DEPTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) dut (
        .clk(clk),
        .reset(reset),
        .start(start),
        .program_length(program_length),
        .sum(sum),
        .cout(cout),
        .overflow(overflow),
        .busy(busy),
        .done(done),
        .pc(pc),
        .opcode(opcode),
        .operand(operand)
    );

    // Generate 100 MHz clock
    initial clk = 1'b0;
    always #5 clk = ~clk;

    initial begin

        // Initialize signals
        reset = 1;
        start = 0;
        program_length = TOTAL_INSTRUCTIONS;
        pixel_count = 0;
        errors = 0;

        // Validate selected bit plane
        if(BIT_PLANE < 0 || BIT_PLANE > 3) begin
            $display("ERROR: Invalid BIT_PLANE parameter");
            $finish;
        end

        #1;

        // Read input image pixels
        $readmemh(
            "C:/DSP_Image_Processing/input_pixels.mem",
            input_pixels
        );

        // Load program memory and data memory
        for(i = 0; i < TOTAL_PIXELS; i = i + 1) begin

            // Validate input pixel
            if((^input_pixels[i]) === 1'bx) begin
                $display("ERROR: Invalid input pixel %0d", i);
                $finish;
            end

            // Instruction 1: RESET
            dut.program_memory_inst.memory[INSTR_PER_PIXEL*i] = 4'h0;
            dut.data_memory_inst.memory[INSTR_PER_PIXEL*i] = 4'd0;

            // Instruction 2: ADD input pixel
            dut.program_memory_inst.memory[INSTR_PER_PIXEL*i+1] = 4'h1;
            dut.data_memory_inst.memory[INSTR_PER_PIXEL*i+1] = input_pixels[i];

            // Instruction 3: AND with mask
            dut.program_memory_inst.memory[INSTR_PER_PIXEL*i+2] = 4'h5;
            dut.data_memory_inst.memory[INSTR_PER_PIXEL*i+2] = MASK;

            // Remaining instructions: Shift right
            for(j = 0; j < BIT_PLANE; j = j + 1) begin

                dut.program_memory_inst.memory[INSTR_PER_PIXEL*i+3+j] = 4'hC;
                dut.data_memory_inst.memory[INSTR_PER_PIXEL*i+3+j] = 4'd0;

            end
        end

        $display("Image pixels and instructions loaded successfully");

        // Select output file according to bit plane
        case(BIT_PLANE)

            3: file_handle = $fopen(
                "C:/DSP_Image_Processing/bit_plane_3_pixels.txt", "w"
            );

            2: file_handle = $fopen(
                "C:/DSP_Image_Processing/bit_plane_2_pixels.txt", "w"
            );

            1: file_handle = $fopen(
                "C:/DSP_Image_Processing/bit_plane_1_pixels.txt", "w"
            );

            0: file_handle = $fopen(
                "C:/DSP_Image_Processing/bit_plane_0_pixels.txt", "w"
            );

            default: begin
                $display("ERROR: Invalid BIT_PLANE parameter");
                $finish;
            end

        endcase

        // Check whether output file opened successfully
        if(file_handle == 0) begin
            $display("ERROR: Unable to open output file");
            $finish;
        end

        // Apply reset
        repeat(2) @(posedge clk);

        // Start DSP execution
        @(negedge clk) begin
            reset = 0;
            start = 1;
        end

        @(negedge clk)
            start = 0;

        $display("DSP execution started");
        $display("Selected bit plane: %0d", BIT_PLANE);
        $display("Mask: %0d", MASK);
        $display("Instructions per pixel: %0d", INSTR_PER_PIXEL);

        // Wait for DSP execution to complete
        wait(done == 1'b1);
        #10;

        // Verify total processed pixels
        if(pixel_count != TOTAL_PIXELS) begin
            errors = errors + 1;
            $display("ERROR: Incorrect pixel count");
        end

        // Close output file
        $fclose(file_handle);

        // Display verification summary
        $display("------------------------------------------");
        $display("BIT PLANE %0d VERIFICATION SUMMARY", BIT_PLANE);
        $display("------------------------------------------");
        $display("Expected pixels  : %0d", TOTAL_PIXELS);
        $display("Processed pixels : %0d", pixel_count);
        $display("Total errors     : %0d", errors);

        if(errors == 0)
            $display("RESULT: ALL TESTS PASSED");
        else
            $display("RESULT: TEST FAILED");

        $display("------------------------------------------");

        $finish;

    end

    // Capture and verify processed pixels
    always @(posedge clk) begin

        // Capture only the last instruction of each pixel
        if(!reset && dut.acc_en &&
           (pc % INSTR_PER_PIXEL == INSTR_PER_PIXEL-1)) begin

            #1; // Wait for accumulator update

            if(pixel_count < TOTAL_PIXELS) begin

                // Calculate expected extracted bit
                expected_result =
                    (input_pixels[pixel_count] & MASK) >> BIT_PLANE;

                // Verify DSP accumulator result
                if(sum !== expected_result) begin
                    errors = errors + 1;
                    $display(
                        "FAIL: Pixel=%0d Actual=%0d Expected=%0d",
                        pixel_count, sum, expected_result
                    );
                end

                // Verify overflow flag
                if(overflow !== 1'b0) begin
                    errors = errors + 1;
                    $display(
                        "ERROR: Unexpected overflow at pixel %0d",
                        pixel_count
                    );
                end

                // Verify carry flag
                if(cout !== 1'b0) begin
                    errors = errors + 1;
                    $display(
                        "ERROR: Incorrect carry at pixel %0d",
                        pixel_count
                    );
                end

                // Extract output pixel (0 or 1)
                output_pixel = sum[3:0];

                // Save processed pixel
                $fwrite(file_handle, "%0d\n", output_pixel);

            end
            else begin
                errors = errors + 1;
                $display("ERROR: Unexpected extra output pixel");
            end

            pixel_count = pixel_count + 1;

        end
    end

    // Simulation timeout protection
    initial begin
        #(TOTAL_INSTRUCTIONS * 30 + 1000);
        $display("ERROR: Simulation timeout");
        $finish;
    end

endmodule