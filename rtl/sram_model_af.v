
`timescale 1ns/1ps

module sram_model_af #(
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 8,
    parameter DEPTH = 256,

    parameter AF_ENABLE = 1,

    parameter [ADDR_WIDTH-1:0] AF_ADDR = 8'd10,
    parameter [ADDR_WIDTH-1:0] AF_ALIAS_ADDR = 8'd20
)(
    input wire clk,
    input wire cs,
    input wire we,

    input wire [ADDR_WIDTH-1:0] addr,
    input wire [DATA_WIDTH-1:0] data_in,

    output reg [DATA_WIDTH-1:0] data_out
);

    reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    reg [ADDR_WIDTH-1:0] physical_addr;

    integer i;

    initial begin
        data_out = {DATA_WIDTH{1'b0}};

        for (i = 0; i < DEPTH; i = i + 1)
            mem[i] = {DATA_WIDTH{1'b0}};
    end

    // Address decoder fault:
    // Logical address AF_ADDR incorrectly selects
    // physical memory location AF_ALIAS_ADDR.
    always @(*) begin

        physical_addr = addr;

        if (AF_ENABLE &&
            (addr == AF_ADDR) &&
            (AF_ADDR != AF_ALIAS_ADDR)) begin

            physical_addr = AF_ALIAS_ADDR;

        end

    end

    // Synchronous SRAM access
    always @(posedge clk) begin

        if (cs) begin

            if (we) begin
                mem[physical_addr] <= data_in;
            end
            else begin
                data_out <= mem[physical_addr];
            end

        end

    end

endmodule
