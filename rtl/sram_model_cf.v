
`timescale 1ns/1ps

module sram_model_cf #(
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 8,
    parameter DEPTH = 256,

    parameter CF_ENABLE = 1,

    parameter [ADDR_WIDTH-1:0] CF_AGGR_ADDR = 8'd10,
    parameter [ADDR_WIDTH-1:0] CF_VICTIM_ADDR = 8'd20,

    parameter integer CF_BIT = 0
)(
    input wire clk,
    input wire cs,
    input wire we,

    input wire [ADDR_WIDTH-1:0] addr,
    input wire [DATA_WIDTH-1:0] data_in,

    output reg [DATA_WIDTH-1:0] data_out
);

    reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    integer i;

    // Initialize SRAM contents
    initial begin
        data_out = {DATA_WIDTH{1'b0}};

        for (i = 0; i < DEPTH; i = i + 1)
            mem[i] = {DATA_WIDTH{1'b0}};
    end

    // Synchronous SRAM operation
    always @(posedge clk) begin

        if (cs) begin

            if (we) begin

                // Normal SRAM write
                mem[addr] <= data_in;

                // Write-induced coupling fault:
                // Writing logic 1 to the aggressor cell
                // unintentionally toggles the victim bit.
                if (CF_ENABLE &&
                    (addr == CF_AGGR_ADDR) &&
                    (CF_AGGR_ADDR != CF_VICTIM_ADDR) &&
                    (data_in[CF_BIT] == 1'b1)) begin

                    mem[CF_VICTIM_ADDR][CF_BIT]
                        <= ~mem[CF_VICTIM_ADDR][CF_BIT];

                end

            end
            else begin

                // Synchronous SRAM read
                data_out <= mem[addr];

            end

        end

    end

endmodule
