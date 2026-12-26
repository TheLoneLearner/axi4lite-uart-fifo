`timescale 1ns/1ps
module tb_sync_fifo;
    localparam int WIDTH = 8, DEPTH = 4;

    logic clk = 0, rst_n = 0, wr_en = 0, rd_en = 0;
    logic [WIDTH-1:0] wr_data = '0, rd_data;
    logic full, empty;
    logic [$clog2(DEPTH):0] count;
    logic [WIDTH-1:0] q[$];          // reference model

    sync_fifo #(.DATA_WIDTH(WIDTH), .DEPTH(DEPTH)) dut (.*);

    always #5 clk = ~clk;

    task automatic step(input logic w, input logic r, input logic [WIDTH-1:0] d);
        bit do_wr, do_rd;
        @(negedge clk);
        wr_en = w; rd_en = r; wr_data = d;
        do_wr = w && (q.size() < DEPTH);
        do_rd = r && (q.size() > 0);
        if (do_rd) assert (rd_data === q[0]) else $fatal(1, "Wrong data");
        @(posedge clk);
        if (do_rd) void'(q.pop_front());
        if (do_wr) q.push_back(d);
        #1;
        assert (full  === (q.size() == DEPTH)) else $fatal(1, "Bad full");
        assert (empty === (q.size() == 0))     else $fatal(1, "Bad empty");
    endtask

    initial begin
        repeat (2) @(negedge clk);
        rst_n = 1;

        repeat (DEPTH + 1) step(1, 0, $urandom);   // fill, then overflow
        step(1, 1, $urandom);                      // read and write at full
        repeat (DEPTH + 1) step(0, 1, '0);         // drain, then underflow
        step(1, 1, $urandom);                      // read and write at empty
        repeat (200) step($urandom, $urandom, $urandom);

        $display("PASS");
        $finish;
    end
endmodule
