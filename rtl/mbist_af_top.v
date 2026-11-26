`timescale 1ns/1ps


module mbist_af_top #(
parameter DATA_WIDTH = 8,
parameter ADDR_WIDTH = 8,
parameter DEPTH = 256,

parameter AF_ENABLE = 1,
parameter [ADDR_WIDTH-1:0] AF_ADDR = 8'd10,
parameter [ADDR_WIDTH-1:0] AF_ALIAS_ADDR = 8'd20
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

sram_model_af #(
.DATA_WIDTH(DATA_WIDTH),
.ADDR_WIDTH(ADDR_WIDTH),
.DEPTH(DEPTH),

.AF_ENABLE(AF_ENABLE),
.AF_ADDR(AF_ADDR),
.AF_ALIAS_ADDR(AF_ALIAS_ADDR)
) u_sram_model (
.clk(clk),
.cs(mem_cs),
.we(mem_we),

.addr(mem_addr),
.data_in(mem_data_in),
.data_out(mem_data_out)
);

endmodule