module sync_fifo #(
    parameter  int DATA_WIDTH = 8,
    parameter  int DEPTH      = 16,            // power of 2, at least 2
    localparam int ADDR_WIDTH = $clog2(DEPTH)
) (
    input  logic                  clk,
    input  logic                  rst_n,       // active-low synchronous reset
    input  logic                  wr_en,
    input  logic [DATA_WIDTH-1:0] wr_data,
    input  logic                  rd_en,
    output logic [DATA_WIDTH-1:0] rd_data,     // valid when !empty
    output logic                  full,
    output logic                  empty,
    output logic [ADDR_WIDTH:0]   count
);

    logic [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    // Extra MSB tracks wrap-around to tell full from empty
    logic [ADDR_WIDTH:0] wr_ptr;
    logic [ADDR_WIDTH:0] rd_ptr;

    logic wr_fire;
    logic rd_fire;

    assign wr_fire = wr_en && !full;
    assign rd_fire = rd_en && !empty;

    assign empty = (wr_ptr == rd_ptr);
    assign full  = (wr_ptr[ADDR_WIDTH]     != rd_ptr[ADDR_WIDTH]) &&
                   (wr_ptr[ADDR_WIDTH-1:0] == rd_ptr[ADDR_WIDTH-1:0]);
    assign count = wr_ptr - rd_ptr;

    // Write pointer and memory write
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            wr_ptr <= '0;
        end else if (wr_fire) begin
            mem[wr_ptr[ADDR_WIDTH-1:0]] <= wr_data;
            wr_ptr <= wr_ptr + 1'b1;
        end
    end

    // First-word fall-through: oldest byte is always visible
    assign rd_data = mem[rd_ptr[ADDR_WIDTH-1:0]];

    // Read pointer
    always_ff @(posedge clk) begin
        if (!rst_n)
            rd_ptr <= '0;
        else if (rd_fire)
            rd_ptr <= rd_ptr + 1'b1;
    end

endmodule
