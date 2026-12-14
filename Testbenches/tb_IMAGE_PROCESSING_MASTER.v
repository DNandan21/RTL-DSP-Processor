`timescale 1ns / 1ps

module tb_IMAGE_PROCESSING_MASTER #(

    parameter WIDTH = 512,
    parameter HEIGHT = 512,
    parameter TOTAL_PIXELS = WIDTH * HEIGHT,

    parameter DATA_WIDTH = 4,
    parameter MAX_INSTR_PER_PIXEL = 6,

    parameter MAX_INSTRUCTIONS =
        TOTAL_PIXELS * MAX_INSTR_PER_PIXEL,

    parameter DEPTH = 2**$clog2(MAX_INSTRUCTIONS),
    parameter ADDR_WIDTH = $clog2(DEPTH),

    parameter BRIGHTNESS_CONSTANT = 4,
    parameter SCALING_CONSTANT = 2,
    parameter BIT_PLANE = 3,
    parameter MASK = 4'b1010,

    parameter MAC_OPERAND = 2,
    parameter ENHANCEMENT_FACTOR = MAC_OPERAND + 1,
    parameter THRESHOLD = 1
);

    // Feature identification
    localparam NEGATIVE          = 0;
    localparam BRIGHTNESS_UP     = 1;
    localparam BRIGHTNESS_DOWN   = 2;
    localparam SCALING_UP        = 3;
    localparam SCALING_DOWN      = 4;
    localparam BIT_PLANE_EXTRACT = 5;
    localparam LOGICAL_MASKING   = 6;
    localparam PIXEL_SCRAMBLING  = 7;
    localparam EDGE_DETECTION    = 8;

    // DSP input signals
    reg clk, reset, start;
    reg [ADDR_WIDTH:0] program_length;

    // DSP output signals
    wire [11:0] sum;
    wire cout, overflow, busy, done;
    wire [ADDR_WIDTH-1:0] pc;
    wire [3:0] opcode, operand;

    // Input image memory
    reg [DATA_WIDTH-1:0] input_pixels [0:TOTAL_PIXELS-1];

    // Testbench internal signals
    reg [3:0] output_pixel;
    reg [11:0] scrambled_pixel;
    reg [11:0] expected_result;
    reg [11:0] pixel_extended;

    reg [3:0] pixel_current;
    reg [3:0] pixel_previous;
    reg [3:0] pixel_max;
    reg [3:0] pixel_min;

    reg expected_cout;
    reg expected_overflow;

    integer active_feature;
    integer instr_per_pixel;
    integer total_instructions;

    integer pixel_count;
    integer scrambled_count;

    integer errors;
    integer total_errors;
    integer passed_features;
    integer failed_features;

    integer file_handle;
    integer scrambled_file;

    integer difference;
    integer raw_result;
    integer instruction_position;

    integer i;

    // Instantiate a single DSP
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


    // ====================================================
    // TASK 1: WRITE INSTRUCTION AND OPERAND INTO MEMORIES
    // ====================================================

    task write_instruction;

        input integer address;
        input [3:0] instruction;
        input [3:0] data;

        begin

            dut.program_memory_inst.memory[address] =
                instruction;

            dut.data_memory_inst.memory[address] =
                data;

        end

    endtask


    // ====================================================
    // TASK 2: CONFIGURE SELECTED FEATURE
    // ====================================================

    task configure_feature;

        input integer feature;

        begin

            active_feature = feature;

            case (feature)

                NEGATIVE:
                    instr_per_pixel = 1;

                BRIGHTNESS_UP,
                BRIGHTNESS_DOWN,
                SCALING_UP,
                SCALING_DOWN,
                LOGICAL_MASKING:
                    instr_per_pixel = 3;

                BIT_PLANE_EXTRACT:
                    instr_per_pixel = 3 + BIT_PLANE;

                PIXEL_SCRAMBLING,
                EDGE_DETECTION:
                    instr_per_pixel = 4;

                default: begin
                    $display("ERROR: Invalid feature");
                    $finish;
                end

            endcase

            total_instructions =
                TOTAL_PIXELS * instr_per_pixel;

            program_length = total_instructions;

            if (total_instructions > DEPTH) begin
                $display("ERROR: Insufficient memory depth");
                $finish;
            end

        end

    endtask


    // ====================================================
    // TASK 3: LOAD PROGRAM AND DATA MEMORIES
    // ====================================================

    task load_program;

        integer p;
        integer j;
        integer base_address;

        begin

            for (p = 0; p < TOTAL_PIXELS; p = p + 1) begin

                base_address = p * instr_per_pixel;

                // Image negative requires only NOT
                if (active_feature == NEGATIVE) begin

                    write_instruction(
                        base_address,
                        4'hB,
                        input_pixels[p]
                    );

                end

                // All remaining features
                else begin

                    // RESET accumulator
                    write_instruction(
                        base_address,
                        4'h0,
                        4'd0
                    );

                    // ADD input pixel into accumulator
                    // Edge detection uses different operands
                    if (active_feature != EDGE_DETECTION) begin

                        write_instruction(
                            base_address + 1,
                            4'h1,
                            input_pixels[p]
                        );

                    end

                    case (active_feature)

                        // Brightness increase
                        BRIGHTNESS_UP: begin

                            write_instruction(
                                base_address + 2,
                                4'h1,
                                BRIGHTNESS_CONSTANT
                            );

                        end

                        // Brightness decrease
                        BRIGHTNESS_DOWN: begin

                            write_instruction(
                                base_address + 2,
                                4'h2,
                                BRIGHTNESS_CONSTANT
                            );

                        end

                        // Intensity scaling x2
                        SCALING_UP: begin

                            write_instruction(
                                base_address + 2,
                                4'h3,
                                SCALING_CONSTANT
                            );

                        end

                        // Intensity scaling x0.5
                        SCALING_DOWN: begin

                            write_instruction(
                                base_address + 2,
                                4'hC,
                                4'd0
                            );

                        end

                        // Bit-plane extraction
                        BIT_PLANE_EXTRACT: begin

                            // AND with selected bit mask
                            write_instruction(
                                base_address + 2,
                                4'h5,
                                2**BIT_PLANE
                            );

                            // Shift selected bit towards LSB
                            for (j = 0; j < BIT_PLANE;
                                 j = j + 1) begin

                                write_instruction(
                                    base_address + 3 + j,
                                    4'hC,
                                    4'd0
                                );

                            end

                        end

                        // OR logical masking
                        LOGICAL_MASKING: begin

                            write_instruction(
                                base_address + 2,
                                4'h6,
                                MASK
                            );

                        end

                        // Pixel scrambling and restoration
                        PIXEL_SCRAMBLING: begin

                            // Rotate right
                            write_instruction(
                                base_address + 2,
                                4'hE,
                                4'd0
                            );

                            // Rotate left
                            write_instruction(
                                base_address + 3,
                                4'hF,
                                4'd0
                            );

                        end

                        // Edge detection using MAC
                        EDGE_DETECTION: begin

                            pixel_current = input_pixels[p];

                            // Handle row boundaries
                            if (p % WIDTH == 0)
                                pixel_previous = pixel_current;
                            else
                                pixel_previous = input_pixels[p-1];

                            // Arrange neighbouring operands
                            if (pixel_current >= pixel_previous) begin

                                pixel_max = pixel_current;
                                pixel_min = pixel_previous;

                            end
                            else begin

                                pixel_max = pixel_previous;
                                pixel_min = pixel_current;

                            end

                            // ADD larger pixel
                            write_instruction(
                                base_address + 1,
                                4'h1,
                                pixel_max
                            );

                            // SUB smaller pixel
                            write_instruction(
                                base_address + 2,
                                4'h2,
                                pixel_min
                            );

                            // MAC enhancement
                            write_instruction(
                                base_address + 3,
                                4'h4,
                                MAC_OPERAND
                            );

                        end

                        default: begin
                            $display("ERROR: Invalid feature");
                            $finish;
                        end

                    endcase

                end

            end

            $display("Program and data memories loaded");

        end

    endtask


    // ====================================================
    // TASK 4: OPEN OUTPUT FILES
    // ====================================================

    task open_output_files;

        begin

            file_handle = 0;
            scrambled_file = 0;

            case (active_feature)

                NEGATIVE:

                    file_handle = $fopen(
                        "C:/DSP_Image_Processing/negative_pixels.txt",
                        "w"
                    );

                BRIGHTNESS_UP:

                    file_handle = $fopen(
                        "C:/DSP_Image_Processing/brightness_increase_pixels.txt",
                        "w"
                    );

                BRIGHTNESS_DOWN:

                    file_handle = $fopen(
                        "C:/DSP_Image_Processing/brightness_decrease_pixels.txt",
                        "w"
                    );

                SCALING_UP:

                    file_handle = $fopen(
                        "C:/DSP_Image_Processing/intensity_scaling_up_pixels.txt",
                        "w"
                    );

                SCALING_DOWN:

                    file_handle = $fopen(
                        "C:/DSP_Image_Processing/intensity_scaling_down_pixels.txt",
                        "w"
                    );

                BIT_PLANE_EXTRACT: begin

                    case (BIT_PLANE)

                        0: file_handle = $fopen(
                            "C:/DSP_Image_Processing/bit_plane_0_pixels.txt",
                            "w"
                        );

                        1: file_handle = $fopen(
                            "C:/DSP_Image_Processing/bit_plane_1_pixels.txt",
                            "w"
                        );

                        2: file_handle = $fopen(
                            "C:/DSP_Image_Processing/bit_plane_2_pixels.txt",
                            "w"
                        );

                        3: file_handle = $fopen(
                            "C:/DSP_Image_Processing/bit_plane_3_pixels.txt",
                            "w"
                        );

                    endcase

                end

                LOGICAL_MASKING:

                    file_handle = $fopen(
                        "C:/DSP_Image_Processing/logical_or_pixels.txt",
                        "w"
                    );

                PIXEL_SCRAMBLING: begin

                    scrambled_file = $fopen(
                        "C:/DSP_Image_Processing/scrambled_pixels.txt",
                        "w"
                    );

                    file_handle = $fopen(
                        "C:/DSP_Image_Processing/restored_pixels.txt",
                        "w"
                    );

                end

                EDGE_DETECTION:

                    file_handle = $fopen(
                        "C:/DSP_Image_Processing/edge_detection_pixels.txt",
                        "w"
                    );

            endcase

            if (file_handle == 0) begin

                $display("ERROR: Unable to open output file");
                $finish;

            end

            if ((active_feature == PIXEL_SCRAMBLING) &&
                (scrambled_file == 0)) begin

                $display("ERROR: Unable to open scrambled file");
                $finish;

            end

        end

    endtask


    // ====================================================
    // TASK 5: CALCULATE EXPECTED DSP RESULT
    // ====================================================

    task calculate_expected_result;

        begin

            pixel_extended =
                {8'b0, input_pixels[pixel_count]};

            // Default expected flags
            expected_cout = 1'b0;
            expected_overflow = 1'b0;

            case (active_feature)

                NEGATIVE: begin

                    expected_result =
                        12'd15 - pixel_extended;

                end

                BRIGHTNESS_UP: begin

                    expected_result =
                        pixel_extended + BRIGHTNESS_CONSTANT;

                end

                BRIGHTNESS_DOWN: begin

                    expected_result =
                        pixel_extended - BRIGHTNESS_CONSTANT;

                    if (pixel_extended < BRIGHTNESS_CONSTANT) begin

                        expected_overflow = 1'b1;
                        expected_cout = 1'b0;

                    end
                    else begin

                        expected_overflow = 1'b0;
                        expected_cout = 1'b1;

                    end

                end

                SCALING_UP: begin

                    expected_result =
                        pixel_extended * SCALING_CONSTANT;

                end

                SCALING_DOWN: begin

                    expected_result =
                        pixel_extended >> 1;

                    expected_cout = pixel_extended[0];

                end

                BIT_PLANE_EXTRACT: begin

                    expected_result =
                        (pixel_extended & (2**BIT_PLANE))
                        >> BIT_PLANE;

                end

                LOGICAL_MASKING: begin

                    expected_result =
                        pixel_extended | MASK;

                end

                PIXEL_SCRAMBLING: begin

                    if (instruction_position == 2) begin

                        expected_result = {
                            pixel_extended[0],
                            pixel_extended[11:1]
                        };

                    end
                    else begin

                        expected_result = pixel_extended;

                    end

                    expected_cout = pixel_extended[0];

                end

                EDGE_DETECTION: begin

                    // Independently calculate pixel difference
                    if (pixel_count % WIDTH == 0)
                        difference = 0;
                    else
                        difference =
                            $signed({
                                1'b0,
                                input_pixels[pixel_count]
                            }) -
                            $signed({
                                1'b0,
                                input_pixels[pixel_count-1]
                            });

                    // Absolute difference
                    if (difference < 0)
                        difference = -difference;

                    // Expected SUB result
                    if (instruction_position == 2) begin

                        expected_result = difference;
                        expected_cout = 1'b1;

                    end

                    // Expected MAC result
                    else begin

                        expected_result =
                            ENHANCEMENT_FACTOR * difference;

                        expected_cout = 1'b0;

                    end

                end

                default: begin

                    expected_result = 12'd0;

                end

            endcase

        end

    endtask


    // ====================================================
    // TASK 6: VERIFY DSP RESULT AND STATUS FLAGS
    // ====================================================

    task verify_result;

        begin

            calculate_expected_result;

            // Verify complete 12-bit accumulator
            if (sum !== expected_result) begin

                errors = errors + 1;

                $display(
                    "FAIL: Feature=%0d Pixel=%0d PC=%0d Actual=%0d Expected=%0d",
                    active_feature,
                    pixel_count,
                    pc,
                    sum,
                    expected_result
                );

            end

            // Verify overflow
            if (overflow !== expected_overflow) begin

                errors = errors + 1;

                $display(
                    "ERROR: Overflow mismatch at pixel %0d",
                    pixel_count
                );

            end

            // Verify carry
            if (cout !== expected_cout) begin

                errors = errors + 1;

                $display(
                    "ERROR: Carry mismatch at pixel %0d",
                    pixel_count
                );

            end

        end

    endtask


    // ====================================================
    // TASK 7: PROCESS AND SAVE OUTPUT PIXEL
    // ====================================================

    task save_output_pixel;

        begin

            case (active_feature)

                // Upper saturation
                BRIGHTNESS_UP,
                SCALING_UP: begin

                    if (sum > 12'd15)
                        output_pixel = 4'd15;
                    else
                        output_pixel = sum[3:0];

                end

                // Lower saturation
                BRIGHTNESS_DOWN: begin

                    if (overflow == 1'b1)
                        output_pixel = 4'd0;
                    else
                        output_pixel = sum[3:0];

                end

                // Edge threshold and saturation
                EDGE_DETECTION: begin

                    if (sum <
                        (ENHANCEMENT_FACTOR * THRESHOLD))

                        output_pixel = 4'd0;

                    else if (sum > 12'd15)

                        output_pixel = 4'd15;

                    else

                        output_pixel = sum[3:0];

                end

                // Remaining features
                default: begin

                    output_pixel = sum[3:0];

                end

            endcase

            // Write processed pixel
            $fwrite(
                file_handle,
                "%0d\n",
                output_pixel
            );

            // Advance to next input pixel
            pixel_count = pixel_count + 1;

        end

    endtask


    // ====================================================
    // TASK 8: EXECUTE SELECTED FEATURE
    // ====================================================

    task execute_feature;

        begin

            // Start DSP execution
            @(negedge clk) begin

                reset = 0;
                start = 1;

            end

            @(negedge clk)
                start = 0;

            $display("DSP execution started");

            // Monitor DSP until program completion
            while (done !== 1'b1) begin

                @(posedge clk);

                if (!reset && dut.acc_en) begin

                    instruction_position =
                        pc % instr_per_pixel;

                    // Capture final instruction or intermediate
                    // SUB / Rotate Right results
                    if (
                        (instruction_position ==
                         instr_per_pixel - 1) ||

                        ((active_feature == PIXEL_SCRAMBLING) &&
                         (instruction_position == 2)) ||

                        ((active_feature == EDGE_DETECTION) &&
                         (instruction_position == 2))
                    ) begin

                        #1; // Wait for accumulator update

                        if (pixel_count < TOTAL_PIXELS) begin

                            // Verify accumulator and flags
                            verify_result;

                            // Save full scrambled result
                            if (
                                (active_feature ==
                                 PIXEL_SCRAMBLING) &&
                                (instruction_position == 2)
                            ) begin

                                scrambled_pixel = sum[11:0];

                                $fwrite(
                                    scrambled_file,
                                    "%0d\n",
                                    scrambled_pixel
                                );

                                scrambled_count =
                                    scrambled_count + 1;

                            end

                            // Save final processed pixel
                            if (instruction_position ==
                                instr_per_pixel - 1) begin

                                save_output_pixel;

                            end

                        end
                        else begin

                            errors = errors + 1;

                            $display(
                                "ERROR: Unexpected extra pixel"
                            );

                        end

                    end

                end

            end

            #10;

        end

    endtask


    // ====================================================
    // TASK 9: RUN COMPLETE FEATURE
    // ====================================================

    task run_feature;

        input integer feature;
        input [8*40-1:0] feature_name;

        begin

            // Reset DSP before loading next feature
            @(negedge clk) begin

                reset = 1;
                start = 0;

            end

            pixel_count = 0;
            scrambled_count = 0;
            errors = 0;

            $display("");
            $display("========================================");
            $display("FEATURE: %0s", feature_name);
            $display("========================================");

            // Configure instruction count
            configure_feature(feature);

            // Load memories
            load_program;

            // Open corresponding output files
            open_output_files;

            $display(
                "Instructions per pixel: %0d",
                instr_per_pixel
            );

            $display(
                "Total instructions: %0d",
                total_instructions
            );

            // Hold reset for two clock cycles
            repeat (2) @(posedge clk);

            // Execute and verify feature
            execute_feature;

            // Verify final pixel count
            if (pixel_count != TOTAL_PIXELS) begin

                errors = errors + 1;

                $display(
                    "ERROR: Incorrect processed pixel count"
                );

            end

            // Verify scrambled pixel count
            if (active_feature == PIXEL_SCRAMBLING) begin

                if (scrambled_count != TOTAL_PIXELS) begin

                    errors = errors + 1;

                    $display(
                        "ERROR: Incorrect scrambled pixel count"
                    );

                end

                $display(
                    "Scrambled pixels: %0d",
                    scrambled_count
                );

                $fclose(scrambled_file);

            end

            // Close processed output file
            $fclose(file_handle);

            // Feature verification summary
            $display(
                "Expected pixels  : %0d",
                TOTAL_PIXELS
            );

            $display(
                "Processed pixels : %0d",
                pixel_count
            );

            $display(
                "Total errors     : %0d",
                errors
            );

            if (errors == 0) begin

                passed_features = passed_features + 1;

                $display("RESULT: PASSED");

            end
            else begin

                failed_features = failed_features + 1;

                $display("RESULT: FAILED");

            end

            total_errors = total_errors + errors;

        end

    endtask


    // ====================================================
    // MAIN TESTBENCH EXECUTION
    // ====================================================

    initial begin

        reset = 1;
        start = 0;
        program_length = 0;

        errors = 0;
        total_errors = 0;

        passed_features = 0;
        failed_features = 0;

        pixel_count = 0;
        scrambled_count = 0;

        #1;

        // Validate configuration
        if ((BIT_PLANE < 0) || (BIT_PLANE > 3) ||
            (THRESHOLD < 0) || (THRESHOLD > 15) ||
            (MAC_OPERAND < 0) || (MAC_OPERAND > 15) ||
            (BRIGHTNESS_CONSTANT < 0) ||
            (BRIGHTNESS_CONSTANT > 15) ||
            (SCALING_CONSTANT < 0) ||
            (SCALING_CONSTANT > 15)) begin

            $display("ERROR: Invalid configuration");
            $finish;

        end

        // Read original image only once
        $readmemh(
            "C:/DSP_Image_Processing/input_pixels.mem",
            input_pixels
        );

        // Verify input image pixels
        for (i = 0; i < TOTAL_PIXELS; i = i + 1) begin

            if ((^input_pixels[i]) === 1'bx) begin

                $display(
                    "ERROR: Invalid input pixel %0d",
                    i
                );

                $finish;

            end

        end

        $display("========================================");
        $display("DSP IMAGE PROCESSING MASTER TESTBENCH");
        $display("========================================");

        $display("Image width  : %0d", WIDTH);
        $display("Image height : %0d", HEIGHT);
        $display("Total pixels : %0d", TOTAL_PIXELS);
        $display("Memory depth : %0d", DEPTH);
        $display("Address width: %0d", ADDR_WIDTH);

        // Execute all features sequentially

        run_feature(
            NEGATIVE,
            "IMAGE NEGATIVE"
        );

        run_feature(
            BRIGHTNESS_UP,
            "BRIGHTNESS INCREASE"
        );

        run_feature(
            BRIGHTNESS_DOWN,
            "BRIGHTNESS DECREASE"
        );

        run_feature(
            SCALING_UP,
            "INTENSITY SCALING UP"
        );

        run_feature(
            SCALING_DOWN,
            "INTENSITY SCALING DOWN"
        );

        run_feature(
            BIT_PLANE_EXTRACT,
            "BIT PLANE EXTRACTION"
        );

        run_feature(
            LOGICAL_MASKING,
            "OR LOGICAL MASKING"
        );

        run_feature(
            PIXEL_SCRAMBLING,
            "PIXEL SCRAMBLING AND RESTORATION"
        );

        run_feature(
            EDGE_DETECTION,
            "EDGE DETECTION USING MAC"
        );

        // Final master verification summary
        $display("");
        $display("========================================");
        $display("MASTER VERIFICATION SUMMARY");
        $display("========================================");

        $display(
            "Total feature tests : 9"
        );

        $display(
            "Passed feature tests: %0d",
            passed_features
        );

        $display(
            "Failed feature tests: %0d",
            failed_features
        );

        $display(
            "Total errors        : %0d",
            total_errors
        );

        if ((total_errors == 0) &&
            (passed_features == 9))

            $display("RESULT: ALL TESTS PASSED");

        else

            $display("RESULT: MASTER TEST FAILED");

        $display("========================================");

        $finish;

    end


    // ====================================================
    // MASTER SIMULATION TIMEOUT
    // ====================================================

    initial begin

        #(9 * MAX_INSTRUCTIONS * 30 + 10000);

        $display("ERROR: Master simulation timeout");

        $finish;

    end

endmodule