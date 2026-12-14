`timescale 1ns / 1ps

module tb_DOWN_COUNTER_4bit;

reg clk;
reg reset;
reg clk_en;

wire [3:0] count;

integer passed;
integer failed;
integer i;

DOWN_COUNTER_4bit DUT(
    .clk(clk),
    .reset(reset),
    .clk_en(clk_en),
    .count(count)
);

initial clk = 0;
always #5 clk = ~clk;

task check;
    input rst;
    input enable;
    input [3:0] expected_count;

    begin
        @(negedge clk);

        reset = rst;
        clk_en = enable;

        @(posedge clk);
        #1;

        if(count === expected_count)
        begin
            passed = passed + 1;
            $display("PASS: Time=%0t count=%d",
                     $time,count);
        end
        else
        begin
            failed = failed + 1;
            $display("FAIL: Time=%0t count=%d Expected=%d",
                     $time,count,expected_count);
        end
    end
endtask

initial
begin
    reset = 1;
    clk_en = 0;

    passed = 0;
    failed = 0;

    check(1,0,4'd15);

    for(i=14; i>=0; i=i-1)
        check(0,1,i[3:0]);

    check(0,1,4'd15);

    check(0,1,4'd14);
    check(0,1,4'd13);

    repeat(3)
        check(0,0,4'd13);

    check(0,1,4'd12);
    check(0,1,4'd11);

    check(1,1,4'd15);

    check(0,1,4'd14);

    check(1,0,4'd15);

    $display("-----------------------------");
    $display("Passed = %0d",passed);
    $display("Failed = %0d",failed);

    if(failed == 0)
        $display("ALL TESTS PASSED");
    else
        $display("TEST FAILED");

    $finish;
end

endmodule