`timescale 1ns / 1ps

module tb_SHIFT_LEFT_8bit;

reg clk;
reg shiftleft_signal;
reg cs_n;
reg data_in;
reg clk_en;

wire [7:0] q;
wire data_out;

integer passed;
integer failed;

SHIFT_LEFT_8bit DUT(
    .clk(clk),
    .shiftleft_signal(shiftleft_signal),
    .cs_n(cs_n),
    .data_in(data_in),
    .clk_en(clk_en),
    .q(q),
    .data_out(data_out)
);

initial clk = 0;

always #5 clk = ~clk;

task check;
    input select;
    input enable;
    input shift;
    input din;
    input [7:0] expected_q;
    input expected_out;

    begin
        @(negedge clk);

        cs_n = select;
        clk_en = enable;
        shiftleft_signal = shift;
        data_in = din;

        @(posedge clk);
        #1;

        if(q === expected_q &&
           data_out === expected_out)
        begin
            passed = passed + 1;
            $display("PASS: Time=%0t q=%b data_out=%b",
                     $time,q,data_out);
        end
        else
        begin
            failed = failed + 1;
            $display("FAIL: Time=%0t q=%b Expected=%b data_out=%b Expected_out=%b",
                     $time,q,expected_q,data_out,expected_out);
        end
    end
endtask

initial
begin
    cs_n = 1;
    clk_en = 0;
    shiftleft_signal = 0;
    data_in = 0;

    passed = 0;
    failed = 0;

    check(1,0,0,0,8'b00000000,0);

    check(0,1,1,1,8'b00000001,0);
    check(0,1,1,0,8'b00000010,0);
    check(0,1,1,1,8'b00000101,0);
    check(0,1,1,1,8'b00001011,0);
    check(0,1,1,0,8'b00010110,0);
    check(0,1,1,0,8'b00101100,0);
    check(0,1,1,1,8'b01011001,0);
    check(0,1,1,0,8'b10110010,0);

    check(0,1,1,0,8'b01100100,1);

    check(0,0,1,1,8'b01100100,1);

    check(0,1,0,1,8'b01100100,1);

    check(0,1,1,1,8'b11001001,0);

    check(1,0,0,0,8'b00000000,0);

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