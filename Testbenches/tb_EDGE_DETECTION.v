`timescale 1ns / 1ps

module tb_EDGE_DETECTION #(
    parameter WIDTH = 512,
    parameter HEIGHT = 512,
    parameter TOTAL_PIXELS = WIDTH * HEIGHT,
    parameter INSTR_PER_PIXEL = 4,
    parameter TOTAL_INSTRUCTIONS = TOTAL_PIXELS * INSTR_PER_PIXEL,
    parameter DEPTH = 2**$clog2(TOTAL_INSTRUCTIONS),
    parameter ADDR_WIDTH = $clog2(DEPTH),
    parameter DATA_WIDTH = 4,
    parameter THRESHOLD = 1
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

    reg [3:0] pixel_current;
    reg [3:0] pixel_previous;
    reg [3:0] pixel_max;
    reg [3:0] pixel_min;
    reg [3:0] output_pixel;

    reg [11:0] expected_result;

    integer i, file_handle, pixel_count, errors;
    integer difference;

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
        errors = 0;

        #1;

        // Read input image pixels
        $readmemh(
            "C:/DSP_Image_Processing/input_pixels.mem",
            input_pixels
        );

        // Verify all input pixels
        for (i = 0; i < TOTAL_PIXELS; i = i + 1) begin

            if ((^input_pixels[i]) === 1'bx) begin
                $display("ERROR: Invalid input pixel %0d", i);
                $finish;
            end

        end

        // Initialize program and data memories
        for (i = 0; i < TOTAL_PIXELS; i = i + 1) begin

            pixel_current = input_pixels[i];

            // Handle first column of every row
            if (i % WIDTH == 0)
                pixel_previous = pixel_current;
            else
                pixel_previous = input_pixels[i-1];

            // Arrange operands to avoid unsigned underflow
            if (pixel_current >= pixel_previous) begin
                pixel_max = pixel_current;
                pixel_min = pixel_previous;
            end
            else begin
                pixel_max = pixel_previous;
                pixel_min = pixel_current;
            end

            // Instruction 1: RESET
            dut.program_memory_inst.memory[4*i] = 4'h0;
            dut.data_memory_inst.memory[4*i] = 4'd0;

            // Instruction 2: ADD larger pixel
            dut.program_memory_inst.memory[4*i+1] = 4'h1;
            dut.data_memory_inst.memory[4*i+1] = pixel_max;

            // Instruction 3: SUB smaller pixel
            dut.program_memory_inst.memory[4*i+2] = 4'h2;
            dut.data_memory_inst.memory[4*i+2] = pixel_min;

            // Instruction 4: MAC for edge enhancement
            dut.program_memory_inst.memory[4*i+3] = 4'h4;
            dut.data_memory_inst.memory[4*i+3] = 4'd2;

        end

        $display("Image pixels and instructions loaded successfully");

        // Open output file
        file_handle = $fopen(
            "C:/DSP_Image_Processing/edge_detection_pixels.txt", "w"
        );

        if (file_handle == 0) begin
            $display("ERROR: Unable to open output file");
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

        // Verify total processed pixels
        if (pixel_count != TOTAL_PIXELS) begin
            errors = errors + 1;
            $display("ERROR: Incorrect pixel count");
        end

        // Close output file
        $fclose(file_handle);

        // Display verification summary
        $display("----------------------------------------");
        $display("EDGE DETECTION VERIFICATION SUMMARY");
        $display("----------------------------------------");
        $display("Expected pixels  : %0d", TOTAL_PIXELS);
        $display("Processed pixels : %0d", pixel_count);
        $display("Total errors     : %0d", errors);

        if (errors == 0)
            $display("RESULT: ALL TESTS PASSED");
        else
            $display("RESULT: TEST FAILED");

        $display("----------------------------------------");

        $finish;

    end

    // Capture and verify DSP results
    always @(posedge clk) begin

        // Capture SUB and MAC instructions
        if (!reset && dut.acc_en &&
            ((pc % 4 == 2) || (pc % 4 == 3))) begin

            #1; // Wait for accumulator update

            if (pixel_count < TOTAL_PIXELS) begin

                // Calculate signed neighbouring pixel difference
                if (pixel_count % WIDTH == 0)
                    difference = 0;
                else
                    difference =
                        $signed({1'b0, input_pixels[pixel_count]}) -
                        $signed({1'b0, input_pixels[pixel_count-1]});

                // Calculate absolute difference
                if (difference < 0)
                    difference = -difference;

                // Calculate expected accumulator result
                if (pc % 4 == 2)
                    expected_result = difference;
                else
                    expected_result = 3 * difference;

                // Verify complete 12-bit accumulator
                if (sum !== expected_result) begin
                    errors = errors + 1;
                    $display(
                        "FAIL: Pixel=%0d PC=%0d Actual=%0d Expected=%0d",
                        pixel_count, pc, sum, expected_result
                    );
                end

                // Verify overflow flag
                if (overflow !== 1'b0) begin
                    errors = errors + 1;
                    $display(
                        "ERROR: Unexpected overflow at pixel %0d",
                        pixel_count
                    );
                end

                // SUB must produce carry = 1 (no borrow)
                if (pc % 4 == 2) begin

                    if (cout !== 1'b1) begin
                        errors = errors + 1;
                        $display(
                            "ERROR: Incorrect SUB carry at pixel %0d",
                            pixel_count
                        );
                    end

                end

                // MAC must produce carry = 0
                else if (pc % 4 == 3) begin

                    if (cout !== 1'b0) begin
                        errors = errors + 1;
                        $display(
                            "ERROR: Incorrect MAC carry at pixel %0d",
                            pixel_count
                        );
                    end

                    // Saturate result to 4-bit pixel range
                    // Suppress weak edges using actual DSP result
                    if (sum < (3 * THRESHOLD))
                         output_pixel = 4'd0;

                    // Saturate strong edges
                    else if (sum > 12'd15)
                         output_pixel = 4'd15;

                    // Preserve remaining edges
                     else
                         output_pixel = sum[3:0];

                    // Save edge-detected pixel
                    $fwrite(file_handle, "%0d\n", output_pixel);

                    // Move to next input pixel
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