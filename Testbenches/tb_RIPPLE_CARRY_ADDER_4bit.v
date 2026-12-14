`timescale 1ns / 1ps

module tb_RIPPLE_CARRY_ADDER_4bit;

reg [3:0] A;
reg [3:0] B;
reg cin;

wire [3:0] sum;
wire cout;

reg [4:0] expected;

integer i, j, k;
integer passed, failed;

RIPPLE_CARRY_ADDER_4bit DUT(
    .A(A),
    .B(B),
    .cin(cin),
    .sum(sum),
    .cout(cout)
);

initial
begin
    A = 0;
    B = 0;
    cin = 0;

    passed = 0;
    failed = 0;

    for(i = 0; i < 16; i = i + 1)
    begin
        for(j = 0; j < 16; j = j + 1)
        begin
            for(k = 0; k < 2; k = k + 1)
            begin
                A = i;
                B = j;
                cin = k;

                expected = {1'b0,A} + {1'b0,B} + cin;

                #10;

                if({cout,sum} === expected)
                    passed = passed + 1;
                else
                begin
                    failed = failed + 1;

                    $display("FAIL: A=%d B=%d cin=%b Result=%d Expected=%d",
                             A,B,cin,{cout,sum},expected);
                end
            end
        end
    end

    $display("--------------------------------");
    $display("RIPPLE CARRY ADDER TEST RESULTS");
    $display("Total tests = %0d",passed + failed);
    $display("Passed      = %0d",passed);
    $display("Failed      = %0d",failed);

    if(failed == 0)
        $display("ALL TESTS PASSED");
    else
        $display("TEST FAILED");

    $finish;
end

endmodule