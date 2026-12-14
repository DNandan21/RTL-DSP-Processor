`timescale 1ns / 1ps

module tb_LOGICAL_MASKING #(
    parameter WIDTH = 512,
    parameter HEIGHT = 512,
    parameter TOTAL_PIXELS = WIDTH * HEIGHT,
    parameter INSTR_PER_PIXEL = 3,
    parameter TOTAL_INSTRUCTIONS = TOTAL_PIXELS * INSTR_PER_PIXEL,
    parameter DEPTH = 2**$clog2(TOTAL_INSTRUCTIONS),
    parameter ADDR_WIDTH = $clog2(DEPTH),
    parameter DATA_WIDTH = 4,
    parameter LOGIC_OPCODE = 4'h6,
    parameter MASK = 4'b1010
);
/*
OR=6
XOR=7
NAND=8
XNOR=9
NOR=10
*/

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

    integer i, file_handle, pixel_count, errors;
    
    reg [11:0] pixel_extended;
    reg [11:0] mask_extended;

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
    
    initial begin
        reset = 1;
        start = 0;
        program_length = TOTAL_INSTRUCTIONS;
        pixel_count = 0;
        errors = 0;

        #1;
        $readmemh(
            "C:/DSP_Image_Processing/input_pixels.mem",
            input_pixels
        );
         for(i=0; i<TOTAL_PIXELS; i=i+1) begin
            if((^input_pixels[i]) === 1'bx) begin
                $display("ERROR: Invalid input pixel %0d", i);
                $finish;
            end
            dut.program_memory_inst.memory[3*i] = 4'h0; //opcode for reset
            dut.data_memory_inst.memory[3*i] = 4'd0; // operand for reset
            dut.program_memory_inst.memory[3*i+1] = 4'h1; //opcode for add
            dut.data_memory_inst.memory[3*i+1] = input_pixels[i];//operand for add ..new acc value= input pixel
            dut.program_memory_inst.memory[3*i+2] = LOGIC_OPCODE; //opcode for selected logical op
            dut.data_memory_inst.memory[3*i+2] = MASK; //new acc=MASK LOGICAL OP input pixel
          end  
          $display("Image pixels and instructions loaded successfully");
          case(LOGIC_OPCODE)

            6: file_handle = $fopen(
                "C:/DSP_Image_Processing/logical_or_pixels.txt", "w"
            );

            7: file_handle = $fopen(
                "C:/DSP_Image_Processing/logical_xor_pixels.txt", "w"
            );

            8: file_handle = $fopen(
                "C:/DSP_Image_Processing/logical_nand_pixels.txt", "w"
            );

            9: file_handle = $fopen(
                "C:/DSP_Image_Processing/logical_xnor_pixels.txt", "w"
            );
            
            10: file_handle = $fopen(
                "C:/DSP_Image_Processing/logical_nor_pixels.txt", "w"
            );

            default: begin
                $display("ERROR: Invalid LOGICAL MASKING parameter");
                $finish;
            end

        endcase

            if(file_handle == 0) begin
            $display("ERROR: Unable to open output file");
            $finish;
            end
            repeat(2)@(posedge clk);
            @(negedge clk)begin
            reset=0;start=1;
            end
            
            @(negedge clk)start=0;
            $display("dsp execution started");
            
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
       
            $display("LOGICAL MASKING VERIFICATION SUMMARY");
            $display("Logical opcode: %h", LOGIC_OPCODE);
       
            $display("Expected pixels  : %0d", TOTAL_PIXELS);
            $display("Processed pixels : %0d", pixel_count);
            $display("Total errors     : %0d", errors);

            if(errors == 0)
                $display("RESULT: ALL TESTS PASSED");
            else
               $display("RESULT: TEST FAILED");

       

        $finish;
            
     end   
    always @(posedge clk) begin
         if(!reset && dut.acc_en && (pc % 3 == 2)) begin
            #1;

            if(pixel_count < TOTAL_PIXELS) begin

                 // Calculate expected raw result
                 pixel_extended = {8'b0, input_pixels[pixel_count]};
                 mask_extended = {8'b0, MASK};
                 
                 case(LOGIC_OPCODE)
                 4'd6:expected_result = pixel_extended|mask_extended;//OR
                 4'd7:expected_result = pixel_extended^mask_extended;//XOR
                 4'd8:expected_result = ~(pixel_extended & mask_extended);//NAND
                 4'd9:expected_result = ~(pixel_extended^mask_extended);//XNOR
                 4'd10:expected_result =~( pixel_extended|mask_extended);//NOR
                 default:expected_result = 12'd0;//default
                 endcase            

                 // Verify DSP result
                if(sum !== expected_result) begin
                errors = errors + 1;
                $display("FAIL: Pixel=%0d Actual=%0d Expected=%0d",
                         pixel_count, sum, expected_result);
                end

               
                // Verify divison overflow flag
                if(overflow !== 1'b0) begin
                     errors = errors + 1;
                     $display("ERROR: Unexpected overflow at pixel %0d",
                              pixel_count);
                  end
                  // Verify the discarded LSB
                  if(cout !== 1'b0) begin
                        errors = errors + 1;
                       $display("ERROR: Incorrect carry at pixel %0d",
                                pixel_count);
                   end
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