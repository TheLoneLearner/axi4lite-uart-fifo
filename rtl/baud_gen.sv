module baud_gen (
    input  logic        clk,
    input  logic        rst_n,     // synchronous, active low
    input  logic [15:0] divisor,   // clocks per tick
    output logic        tick       // high for one clock per period
);
    logic [15:0] cnt;
    logic [15:0] target;

    // divisor 0 or 1: tick stays high every clock
    assign target = (divisor <= 16'd1) ? 16'd0 : divisor - 16'd1;

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            cnt  <= 16'd0;
            tick <= 1'b0;
        end else if (cnt >= target) begin
            cnt  <= 16'd0;
            tick <= 1'b1;
        end else begin
            cnt  <= cnt + 16'd1;
            tick <= 1'b0;
        end
    end
endmodule
