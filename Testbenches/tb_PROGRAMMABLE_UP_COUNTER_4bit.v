`timescale 1ns / 1ps

module tb_PROGRAMMABLE_UP_COUNTER_4bit;

reg clk;
reg reset;
reg clk_en;
reg load;
reg [3:0] parallel_in;

wire [3:0] count;

integer passed;
integer failed;
integer i;

PROGRAMMABLE_UP_COUNTER_4bit DUT(
    .clk(clk),
    .reset(reset),
    .clk_en(clk_en),
    .load(load),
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
    input [3:0] expected_max;

    begin
        @(negedge clk);

        reset = rst;
        clk_en = enable;
        load = ld;
        parallel_in = din;

        @(posedge clk);
        #1;

        if(count === expected_count &&
           DUT.max_count === expected_max)
        begin
            passed = passed + 1;
            $display("PASS: Time=%0t count=%d max=%d",
                     $time,count,DUT.max_count);
        end
        else
        begin
            failed = failed + 1;
            $display("FAIL: count=%d Expected=%d max=%d Expected_max=%d",
                     count,expected_count,
                     DUT.max_count,expected_max);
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

    check(1,0,0,0,0,15);

    check(0,1,1,5,0,5);

    for(i=1; i<=5; i=i+1)
        check(0,1,0,0,i[3:0],5);

    check(0,1,0,0,0,5);
    check(0,1,0,0,1,5);
    check(0,1,0,0,2,5);

    check(0,0,0,0,2,5);
    check(0,0,1,8,2,5);

    check(0,1,1,3,0,3);

    for(i=1; i<=3; i=i+1)
        check(0,1,0,0,i[3:0],3);

    check(0,1,0,0,0,3);

    check(0,1,1,0,0,0);

    repeat(3)
        check(0,1,0,0,0,0);

    check(0,1,1,15,0,15);

    for(i=1; i<=15; i=i+1)
        check(0,1,0,0,i[3:0],15);

    check(0,1,0,0,0,15);

    check(0,1,0,0,1,15);

    check(1,1,1,7,0,15);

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