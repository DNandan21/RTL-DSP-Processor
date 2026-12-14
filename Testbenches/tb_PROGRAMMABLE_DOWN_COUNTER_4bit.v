`timescale 1ns / 1ps

module tb_PROGRAMMABLE_DOWN_COUNTER_4bit;

reg clk;
reg reset;
reg load;
reg clk_en;
reg [3:0] parallel_in;

wire [3:0] count;

integer passed;
integer failed;
integer i;

PROGRAMMABLE_DOWN_COUNTER_4bit DUT(
    .clk(clk),
    .reset(reset),
    .load(load),
    .clk_en(clk_en),
    .parallel_in(parallel_in),
    .count(count)
);

initial clk = 0;
always #5 clk = ~clk;

task check;
    input rst;
    input enable;
    input ld;
    input [3:0] din;
    input [3:0] expected_count;
    input [3:0] expected_start;

    begin
        @(negedge clk);

        reset = rst;
        clk_en = enable;
        load = ld;
        parallel_in = din;

        @(posedge clk);
        #1;

        if(count === expected_count &&
           DUT.start_count === expected_start)
        begin
            passed = passed + 1;
            $display("PASS: Time=%0t count=%d start_count=%d",
                     $time,count,DUT.start_count);
        end
        else
        begin
            failed = failed + 1;
            $display("FAIL: count=%d Expected=%d start_count=%d Expected_start=%d",
                     count,expected_count,
                     DUT.start_count,expected_start);
        end
    end
endtask

initial
begin
    reset = 1;
    clk_en = 0;
    load = 0;
    parallel_in = 0;

    passed = 0;
    failed = 0;

    check(1,0,0,0,15,15);

    check(0,1,1,5,5,5);

    for(i=4; i>=0; i=i-1)
        check(0,1,0,0,i[3:0],5);

    check(0,1,0,0,5,5);
    check(0,1,0,0,4,5);
    check(0,1,0,0,3,5);

    check(0,0,0,0,3,5);
    check(0,0,1,8,3,5);

    check(0,1,1,2,2,2);

    for(i=1; i>=0; i=i-1)
        check(0,1,0,0,i[3:0],2);

    check(0,1,0,0,2,2);

    check(0,1,1,0,0,0);

    repeat(3)
        check(0,1,0,0,0,0);

    check(0,1,1,15,15,15);

    for(i=14; i>=0; i=i-1)
        check(0,1,0,0,i[3:0],15);

    check(0,1,0,0,15,15);
    check(0,1,0,0,14,15);

    check(1,1,1,7,15,15);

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