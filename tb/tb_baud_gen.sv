`timescale 1ns/1ps
module tb_baud_gen;
    logic clk = 0, rst_n = 0, tick;
    logic [15:0] divisor = 27;

    baud_gen dut (.*);
    always #10 clk = ~clk;   // 50 MHz

    task automatic check(input logic [15:0] d);
        int n, p;
        p = (d == 0) ? 1 : d;
        divisor = d;
        do @(negedge clk); while (!tick);
        repeat (5) begin
            n = 0;
            do begin @(negedge clk); n++; end while (!tick);
            assert (n == p) else $fatal(1, "divisor %0d: period %0d", d, n);
        end
    endtask

    initial begin
        repeat (3) @(negedge clk);
        assert (!tick) else $fatal(1, "tick high in reset");
        rst_n = 1;

        check(27); check(1); check(0); check(2); check(100);

        // shrink the divisor in the middle of a count
        repeat (50) @(negedge clk);
        divisor = 10;
        @(negedge clk);
        assert (tick) else $fatal(1, "shrink not handled");
        check(10);

        $display("PASS");
        $finish;
    end

    initial begin #1ms; $fatal(1, "timeout"); end
endmodule
