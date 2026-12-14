`timescale 1ns / 1ps

module tb_IMAGE_NEGATIVE #(
    parameter WIDTH = 512,
    parameter HEIGHT = 512,
    parameter TOTAL_PIXELS = WIDTH * HEIGHT,
    parameter DEPTH = TOTAL_PIXELS,
    parameter ADDR_WIDTH = $clog2(DEPTH),
    parameter DATA_WIDTH = 4
);

    reg clk;
    reg reset;
    reg start;
    reg [ADDR_WIDTH:0] program_length;

    wire [11:0] sum;
    wire cout, overflow, busy, done;
    wire [ADDR_WIDTH-1:0] pc;
    wire [3:0] opcode, operand;

    reg [DATA_WIDTH-1:0] input_pixels [0:TOTAL_PIXELS-1];

    integer i, file_handle, pixel_count, errors;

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

    // Clock initialization
    initial clk = 1'b0;

    // Generate 100 MHz clock
    always #5 clk = ~clk;

    // Main simulation control
    initial begin
        reset = 1;
        start = 0;
        program_length = TOTAL_PIXELS;
        pixel_count = 0;
        errors = 0;

        #1;

        // Read image pixels from external file
        $readmemh(
            "C:/DSP_Image_Processing/input_pixels.mem",
            input_pixels
        );

        // Initialize DSP memories
        for(i=0; i<TOTAL_PIXELS; i=i+1) begin

            // Check for missing or unknown input pixels
            if((^input_pixels[i]) === 1'bx) begin
                $display("ERROR: Invalid input pixel %0d", i);
                $finish;
            end

            dut.program_memory_inst.memory[i] = 4'hB;
            dut.data_memory_inst.memory[i] = input_pixels[i];
        end

        $display("Image pixels and instructions loaded successfully");

        // Open output file
        file_handle = $fopen(
            "C:/DSP_Image_Processing/negative_pixels.txt",
            "w"
        );

        if(file_handle == 0) begin
            $display("ERROR: Unable to open output file");
            $finish;
        end

        // Active-high reset for two clock cycles
        repeat(2) @(posedge clk);
        @(negedge clk);
        reset = 0;

        // Generate start pulse
        start = 1;
        @(negedge clk);
        start = 0;

        $display("DSP execution started");

        // Wait for DSP completion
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
       
        $display("IMAGE NEGATIVE VERIFICATION SUMMARY");
       
        $display("Expected pixels  : %0d", TOTAL_PIXELS);
        $display("Processed pixels : %0d", pixel_count);
        $display("Total errors     : %0d", errors);

        if(errors == 0)
            $display("RESULT: ALL TESTS PASSED");
        else
            $display("RESULT: TEST FAILED");

       

        $finish;
    end

    // Capture and verify each processed pixel
    always @(posedge clk) begin
        if(!reset && dut.acc_en) begin

            #1; // Wait for accumulator update

            if(pixel_count < TOTAL_PIXELS) begin

                // Verify DSP output
                if(sum !== (12'd15 - input_pixels[pixel_count])) begin
                    errors = errors + 1;

                    $display(
                        "FAIL: Pixel %0d, Input=%0d, Output=%0d, Expected=%0d",
                        pixel_count,
                        input_pixels[pixel_count],
                        sum,
                        (12'd15 - input_pixels[pixel_count])
                    );
                end

                // Save actual DSP output
                $fwrite(file_handle, "%0d\n", sum);

            end else begin
                errors = errors + 1;
                $display("ERROR: Unexpected extra output pixel");
            end

            // Increment processed pixel count
            pixel_count = pixel_count + 1;
        end
    end

    // Simulation timeout protection
    initial begin
        #(TOTAL_PIXELS * 30 + 1000);
        $display("ERROR: Simulation timeout");
        $finish;
    end

endmodule