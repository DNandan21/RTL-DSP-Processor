`timescale 1ns / 1ps

module tb_PIXEL_SCRAMBLING #(
    parameter WIDTH = 512,
    parameter HEIGHT = 512,
    parameter TOTAL_PIXELS = WIDTH * HEIGHT,
    parameter INSTR_PER_PIXEL = 4,
    parameter TOTAL_INSTRUCTIONS = TOTAL_PIXELS * INSTR_PER_PIXEL,
    parameter DEPTH = 2**$clog2(TOTAL_INSTRUCTIONS),
    parameter ADDR_WIDTH = $clog2(DEPTH),
    parameter DATA_WIDTH = 4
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

    reg [11:0] scrambled_pixel;
    reg [3:0] restored_pixel;
    reg [11:0] expected_result;
    reg [11:0] pixel_extended;

    integer i, pixel_count, errors;
    integer scrambled_count;
    integer scrambled_file, restored_file;

    // Instantiate DSP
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

        reset = 1;
        start = 0;
        program_length = TOTAL_INSTRUCTIONS;
        pixel_count = 0;
        scrambled_count = 0;
        errors = 0;

        #1;

        // Read input image pixels
        $readmemh(
            "C:/DSP_Image_Processing/input_pixels.mem",
            input_pixels
        );

        // Initialize program and data memories
        for(i=0; i<TOTAL_PIXELS; i=i+1) begin

            // Check for invalid input pixels
            if((^input_pixels[i]) === 1'bx) begin
                $display("ERROR: Invalid input pixel %0d", i);
                $finish;
            end

            // Instruction 1: RESET
            dut.program_memory_inst.memory[4*i] = 4'h0;
            dut.data_memory_inst.memory[4*i] = 4'd0;

            // Instruction 2: ADD input pixel
            dut.program_memory_inst.memory[4*i+1] = 4'h1;
            dut.data_memory_inst.memory[4*i+1] = input_pixels[i];

            // Instruction 3: Rotate Right
            dut.program_memory_inst.memory[4*i+2] = 4'hE;
            dut.data_memory_inst.memory[4*i+2] = 4'd0;

            // Instruction 4: Rotate Left
            dut.program_memory_inst.memory[4*i+3] = 4'hF;
            dut.data_memory_inst.memory[4*i+3] = 4'd0;

        end

        $display("Image pixels and instructions loaded successfully");

        // Open scrambled output file
        scrambled_file = $fopen(
            "C:/DSP_Image_Processing/scrambled_pixels.txt", "w"
        );

        // Open restored output file
        restored_file = $fopen(
            "C:/DSP_Image_Processing/restored_pixels.txt", "w"
        );

        // Verify both files opened successfully
        if((scrambled_file == 0) || (restored_file == 0)) begin
            $display("ERROR: Unable to open output files");
            $finish;
        end

        // Reset DSP
        repeat(2) @(posedge clk);

        // Start DSP execution
        @(negedge clk) begin
            reset = 0;
            start = 1;
        end

        @(negedge clk)
            start = 0;

        $display("DSP execution started");

        // Wait for program completion
        wait(done == 1'b1);
        #10;

        // Verify scrambled pixel count
        if(scrambled_count != TOTAL_PIXELS) begin
            errors = errors + 1;
            $display("ERROR: Incorrect scrambled pixel count");
        end

        // Verify restored pixel count
        if(pixel_count != TOTAL_PIXELS) begin
            errors = errors + 1;
            $display("ERROR: Incorrect restored pixel count");
        end

        // Close both output files
        $fclose(scrambled_file);
        $fclose(restored_file);

        // Display verification summary
        $display("----------------------------------------");
        $display("PIXEL SCRAMBLING VERIFICATION SUMMARY");
        $display("----------------------------------------");
        $display("Expected pixels  : %0d", TOTAL_PIXELS);
        $display("Scrambled pixels : %0d", scrambled_count);
        $display("Restored pixels  : %0d", pixel_count);
        $display("Total errors     : %0d", errors);

        if(errors == 0)
            $display("RESULT: ALL TESTS PASSED");
        else
            $display("RESULT: TEST FAILED");

        $display("----------------------------------------");

        $finish;

    end

    // Capture and verify DSP results
    always @(posedge clk) begin

        // Capture only RR and RL instructions
        if(!reset && dut.acc_en &&
           ((pc % 4 == 2) || (pc % 4 == 3))) begin

            #1; // Wait for accumulator update

            if(pixel_count < TOTAL_PIXELS) begin

                // Extend original pixel to 12 bits
                pixel_extended = {8'b0, input_pixels[pixel_count]};

                // Calculate expected result
                if(pc % 4 == 2)
                    expected_result = {
                        pixel_extended[0],
                        pixel_extended[11:1]
                    }; // Rotate right
                else
                    expected_result = pixel_extended; // Restoration

                // Verify complete 12-bit accumulator
                if(sum !== expected_result) begin
                    errors = errors + 1;
                    $display(
                        "FAIL: Pixel=%0d PC=%0d Actual=%0d Expected=%0d",
                        pixel_count, pc, sum, expected_result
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

                // Both rotations return original LSB as cout
                if(cout !== input_pixels[pixel_count][0]) begin
                    errors = errors + 1;
                    $display(
                        "ERROR: Incorrect carry at pixel %0d",
                        pixel_count
                    );
                end

                // Capture scrambled result after RR
                if(pc % 4 == 2) begin

                    scrambled_pixel = sum[11:0];

                    // Preserve entire 12-bit scrambled value
                    $fwrite(
                        scrambled_file, "%0d\n", scrambled_pixel
                    );

                    scrambled_count = scrambled_count + 1;

                end

                // Capture restored result after RL
                else if(pc % 4 == 3) begin

                    restored_pixel = sum[3:0];

                    // Save restored 4-bit pixel
                    $fwrite(
                        restored_file, "%0d\n", restored_pixel
                    );

                    // Increment only after restoration
                    pixel_count = pixel_count + 1;

                end

            end

            else begin
                errors = errors + 1;
                $display("ERROR: Unexpected extra output pixel");
            end

        end

    end

    // Simulation timeout protection
    initial begin
        #(TOTAL_INSTRUCTIONS * 30 + 1000);
        $display("ERROR: Simulation timeout");
        $finish;
    end

endmodule