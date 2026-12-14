`timescale 1ns / 1ps

module tb_CARRY_LOOKAHEAD_ADDER_4bit;

reg [3:0] A, B;
reg cin;

wire [3:0] sum;
wire cout;

integer passed, failed;

CARRY_LOOKAHEAD_ADDER_4bit DUT(
    .A(A),
    .B(B),
    .cin(cin),
    .sum(sum),
    .cout(cout)
);

task check;
    input [3:0] a, b;
    input c;
    input [4:0] expected;

    begin
        A = a;
        B = b;
        cin = c;

        #20;

        if({cout,sum} === expected)
        begin
            passed = passed + 1;
            $display("PASS: A=%d B=%d cin=%b sum=%d cout=%b",
                     A,B,cin,sum,cout);
        end
        else
        begin
            failed = failed + 1;
            $display("FAIL: Result=%d Expected=%d",
                     {cout,sum},expected);
        end
    end
endtask

initial
begin
    passed = 0;
    failed = 0;

    check(4'd3,  4'd5,  1'b0, 5'd8);
    check(4'd9,  4'd7,  1'b0, 5'd16);
    check(4'd15, 4'd0,  1'b1, 5'd16);
    check(4'd15, 4'd15, 1'b1, 5'd31);

    $display("------------------------");
    $display("Passed = %0d",passed);
    $display("Failed = %0d",failed);

    if(failed == 0)
        $display("ALL TESTS PASSED");
    else
        $display("TEST FAILED");

    $finish;
end

endmodule