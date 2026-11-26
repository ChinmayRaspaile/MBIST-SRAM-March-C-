
`timescale 1ns/1ps

module mbist_cf_top #(
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 8,
    parameter DEPTH = 256,

    parameter CF_ENABLE = 1,
    parameter [ADDR_WIDTH-1:0] CF_AGGR_ADDR = 8'd10,
    parameter [ADDR_WIDTH-1:0] CF_VICTIM_ADDR = 8'd20,
    parameter integer CF_BIT = 0
)(
    input wire clk,
    input wire reset,
    input wire start,

    output wire busy,
    output wire done,
    output wire fail,

    output wire [31:0] error_count,
    output wire [7:0] fail_addr
);

    wire mem_cs;
    wire mem_we;

    wire [ADDR_WIDTH-1:0] mem_addr;
    wire [DATA_WIDTH-1:0] mem_data_in;
    wire [DATA_WIDTH-1:0] mem_data_out;

    // Existing March C- controller
    mbist_controller #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH),
        .DEPTH(DEPTH)
    ) u_mbist_controller (
        .clk(clk),
        .reset(reset),
        .start(start),

        .busy(busy),
        .done(done),
        .fail(fail),

        .error_count(error_count),
        .fail_addr(fail_addr),

        .mem_cs(mem_cs),
        .mem_we(mem_we),
        .mem_addr(mem_addr),
        .mem_data_in(mem_data_in),
        .mem_data_out(mem_data_out)
    );

    // Coupling-fault SRAM
    sram_model_cf #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH),
        .DEPTH(DEPTH),

        .CF_ENABLE(CF_ENABLE),
        .CF_AGGR_ADDR(CF_AGGR_ADDR),
        .CF_VICTIM_ADDR(CF_VICTIM_ADDR),
        .CF_BIT(CF_BIT)
    ) u_sram_model (
        .clk(clk),
        .cs(mem_cs),
        .we(mem_we),

        .addr(mem_addr),
        .data_in(mem_data_in),
        .data_out(mem_data_out)
    );

endmodule
