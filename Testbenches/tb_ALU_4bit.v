`timescale 1ns / 1ps

module tb_ALU_4bit;

    reg clk;
    reg reset;
    reg parallel_load;
    reg feedback_select;
    reg acc_en;
    reg add_sub;
    reg [3:0] A;
    reg [3:0] B;

    wire [3:0] sum;
    wire cout;

    integer passed = 0;
    integer failed = 0;

    ALU_4bit DUT(
        .clk(clk),
        .reset(reset),
        .parallel_load(parallel_load),
        .feedback_select(feedback_select),
        .acc_en(acc_en),
        .add_sub(add_sub),
        .A(A),
        .B(B),
        .sum(sum),
        .cout(cout)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    task check;
        input [4:0] expected;
        input [255:0] test_name;
        begin
            @(posedge clk);
            #1;

            if({cout,sum} === expected)
            begin
                passed = passed + 1;
                $display("PASS: %0s | sum=%d cout=%b",
                         test_name,sum,cout);
            end
            else
            begin
                failed = failed + 1;
                $display("FAIL: %0s | Expected=%b Actual=%b",
                         test_name,expected,{cout,sum});
            end
        end
    endtask

    task load_operands;
        input [3:0] a;
        input [3:0] b;
        begin
            @(negedge clk);
            A = a;
            B = b;
            parallel_load = 1;
            acc_en = 0;

            @(posedge clk);
            #1;

            @(negedge clk);
            parallel_load = 0;
        end
    endtask

    initial
    begin
        reset = 1;
        parallel_load = 0;
        feedback_select = 0;
        acc_en = 0;
        add_sub = 0;
        A = 0;
        B = 0;

        check(5'b00000,"RESET");

        @(negedge clk);
        reset = 0;

        load_operands(4'd3,4'd5);
        acc_en = 1;
        feedback_select = 0;
        add_sub = 0;

        check(5'b01000,"ADDITION 3+5");

        @(negedge clk);
        feedback_select = 1;

        check(5'b01101,"ACCUMULATION 8+5");

        @(negedge clk);

        check(5'b10010,"ACCUMULATION 13+5");

        @(negedge clk);
        acc_en = 0;
        A = 4'd15;
        B = 4'd15;

        check(5'b10010,"ACCUMULATOR HOLD");

        @(negedge clk);
        acc_en = 1;
        feedback_select = 0;

        check(5'b01000,"INPUT REGISTER HOLD");

        load_operands(4'd9,4'd7);
        feedback_select = 0;
        acc_en = 1;
        add_sub = 0;

        check(5'b10000,"ADDITION WITH CARRY");

        load_operands(4'd9,4'd3);
        feedback_select = 0;
        acc_en = 1;
        add_sub = 1;

        check(5'b10110,"SUBTRACTION 9-3");

        @(negedge clk);
        feedback_select = 1;

        check(5'b10011,"FEEDBACK SUBTRACTION 6-3");

        load_operands(4'd3,4'd5);
        feedback_select = 0;
        acc_en = 1;
        add_sub = 1;

        check(5'b01110,"SUBTRACTION WITH BORROW");

        load_operands(4'd5,4'd5);
        feedback_select = 0;
        acc_en = 1;
        add_sub = 1;

        check(5'b10000,"SUBTRACTION 5-5");

        @(negedge clk);
        reset = 1;

        check(5'b00000,"FINAL RESET");

        $display("--------------------------------");
        $display("TOTAL TESTS = %0d",passed+failed);
        $display("PASSED      = %0d",passed);
        $display("FAILED      = %0d",failed);
        $display("--------------------------------");

        if(failed == 0)
            $display("ALL TESTS PASSED");
        else
            $display("TEST FAILED");

        $finish;
    end

endmodule