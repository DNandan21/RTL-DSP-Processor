`timescale 1ns / 1ps

module tb_UNIVERSAL_SHIFT_REGISTER_8bit;

reg clk;
reg cs_n;
reg clk_en;
reg shiftright_signal;
reg shiftleft_signal;
reg parallel_load;
reg data_in;
reg [7:0] parallel_in;

wire [7:0] q;
wire data_out;

integer passed;
integer failed;

UNIVERSAL_SHIFT_REGISTER_8bit DUT(
    .clk(clk),
    .cs_n(cs_n),
    .clk_en(clk_en),
    .shiftright_signal(shiftright_signal),
    .shiftleft_signal(shiftleft_signal),
    .parallel_load(parallel_load),
    .data_in(data_in),
    .parallel_in(parallel_in),
    .q(q),
    .data_out(data_out)
);

initial clk = 0;
always #5 clk = ~clk;

task check;
    input select;
    input enable;
    input load;
    input right;
    input left;
    input din;
    input [7:0] pin;
    input [7:0] expected_q;
    input expected_out;

    begin
        @(negedge clk);

        cs_n = select;
        clk_en = enable;
        parallel_load = load;
        shiftright_signal = right;
        shiftleft_signal = left;
        data_in = din;
        parallel_in = pin;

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
    parallel_load = 0;
    shiftright_signal = 0;
    shiftleft_signal = 0;
    data_in = 0;
    parallel_in = 0;

    passed = 0;
    failed = 0;

    check(1,0,0,0,0,0,8'h00,8'h00,0);

    check(0,1,1,0,0,0,8'hB7,8'hB7,0);

    check(0,1,0,1,0,1,8'h00,8'hDB,1);
    check(0,1,0,1,0,0,8'h00,8'h6D,1);

    check(0,1,0,0,1,1,8'h00,8'hDB,0);
    check(0,1,0,0,1,0,8'h00,8'hB6,1);

    check(0,1,0,0,0,1,8'hFF,8'hB6,1);

    check(0,1,0,1,1,1,8'hFF,8'hB6,1);

    check(0,0,1,0,0,0,8'hAA,8'hB6,1);
    check(0,0,0,1,0,1,8'h00,8'hB6,1);
    check(0,0,0,0,1,1,8'h00,8'hB6,1);

    check(0,1,1,1,1,0,8'hA5,8'hA5,1);

    check(0,1,0,1,0,0,8'h00,8'h52,1);
    check(0,1,0,0,1,1,8'h00,8'hA5,0);

    check(1,1,1,1,1,1,8'hFF,8'h00,0);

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