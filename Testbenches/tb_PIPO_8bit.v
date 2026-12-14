`timescale 1ns / 1ps

module tb_PIPO_8bit;

reg clk;
reg parallel_load;
reg cs_n;
reg clk_en;
reg [7:0] data_in;

wire [7:0] q;

integer passed;
integer failed;

PIPO_8bit DUT(
    .clk(clk),
    .parallel_load(parallel_load),
    .cs_n(cs_n),
    .clk_en(clk_en),
    .data_in(data_in),
    .q(q)
);

initial clk = 0;
always #5 clk = ~clk;

task check;
    input select;
    input enable;
    input load;
    input [7:0] din;
    input [7:0] expected_q;

    begin
        @(negedge clk);

        cs_n = select;
        clk_en = enable;
        parallel_load = load;
        data_in = din;

        @(posedge clk);
        #1;

        if(q === expected_q)
        begin
            passed = passed + 1;
            $display("PASS: Time=%0t q=%b",
                     $time,q);
        end
        else
        begin
            failed = failed + 1;
            $display("FAIL: Time=%0t q=%b Expected=%b",
                     $time,q,expected_q);
        end
    end
endtask

initial
begin
    cs_n = 1;
    clk_en = 0;
    parallel_load = 0;
    data_in = 0;

    passed = 0;
    failed = 0;

    check(1,0,0,8'h00,8'h00);

    check(0,1,1,8'hAA,8'hAA);
    check(0,1,1,8'h55,8'h55);
    check(0,1,1,8'hFF,8'hFF);
    check(0,1,1,8'h00,8'h00);
    check(0,1,1,8'hB6,8'hB6);

    check(0,0,1,8'hAA,8'hB6);
    check(0,1,0,8'h55,8'hB6);
    check(0,0,0,8'hFF,8'hB6);

    check(0,1,1,8'hC3,8'hC3);

    check(1,1,1,8'hFF,8'h00);

    check(0,1,1,8'h81,8'h81);

    check(1,0,0,8'h00,8'h00);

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