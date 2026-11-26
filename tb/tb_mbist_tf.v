`timescale 1ns/1ps


module tb_mbist_tf;

reg clk;
reg reset;
reg start;

wire busy_01;
wire done_01;
wire fail_01;
wire [31:0] errors_01;
wire [7:0] fail_addr_01;

wire busy_10;
wire done_10;
wire fail_10;
wire [31:0] errors_10;
wire [7:0] fail_addr_10;

integer detected_count;

// 0-to-1 transition fault
mbist_tf_top #(
.DATA_WIDTH(8),
.ADDR_WIDTH(8),
.DEPTH(256),

.TF_ENABLE(1),
.TF_ADDR(8'd10),
.TF_BIT(0),
.TF_DIRECTION(1)
) dut_tf01 (
.clk(clk),
.reset(reset),
.start(start),

.busy(busy_01),
.done(done_01),
.fail(fail_01),
.error_count(errors_01),
.fail_addr(fail_addr_01)
);

// 1-to-0 transition fault
mbist_tf_top #(
.DATA_WIDTH(8),
.ADDR_WIDTH(8),
.DEPTH(256),

.TF_ENABLE(1),
.TF_ADDR(8'd10),
.TF_BIT(0),
.TF_DIRECTION(0)
) dut_tf10 (
.clk(clk),
.reset(reset),
.start(start),

.busy(busy_10),
.done(done_10),
.fail(fail_10),
.error_count(errors_10),
.fail_addr(fail_addr_10)
);

// 100 MHz clock
initial begin
clk = 1'b0;
forever #5 clk = ~clk;
end

initial begin

$dumpfile("waves/mbist_tf_test.vcd");
$dumpvars(0, tb_mbist_tf);

reset = 1'b1;
start = 1'b0;

detected_count = 0;

#20;
reset = 1'b0;

#20;
start = 1'b1;

#10;
start = 1'b0;

$display("");
$display("========================================");
$display("     MBIST TRANSITION FAULT TEST");
$display("========================================");
$display("Memory       : 256 x 8");
$display("Algorithm    : March C-");
$display("Fault Address: 10");
$display("Fault Bit    : 0");
$display("");

wait(done_01 && done_10);
#1;

$display("----------------------------------------");
$display("FAULT TYPE       RESULT    ERRORS");
$display("----------------------------------------");

if (fail_01 && errors_01 == 2 &&
fail_addr_01 == 10) begin

detected_count = detected_count + 1;

$display("0-to-1           DETECTED  %0d",
errors_01);

end
else begin

$display("0-to-1           FAILED    %0d",
errors_01);

end

if (fail_10 && errors_10 == 2 &&
fail_addr_10 == 10) begin

detected_count = detected_count + 1;

$display("1-to-0           DETECTED  %0d",
errors_10);

end
else begin

$display("1-to-0           FAILED    %0d",
errors_10);

end

$display("----------------------------------------");

$display("Transition Faults : 2");
$display("Detected Faults    : %0d",
detected_count);

$display("Fault Coverage     : %0d%%",
detected_count * 50);

$display("");

if (detected_count == 2) begin
$display("========================================");
$display("    TRANSITION FAULT TEST PASS");
$display("========================================");
end
else begin
$display("========================================");
$display("    TRANSITION FAULT TEST FAILED");
$display("========================================");
end

$display("");
$display("SIMULATION FINISHED");

#20;
$finish;
end

// Timeout
initial begin
#200000;
$display("ERROR: TRANSITION FAULT TEST TIMEOUT!");
$finish;
end

endmodule