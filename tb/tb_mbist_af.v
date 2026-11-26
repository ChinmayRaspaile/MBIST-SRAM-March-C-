
`timescale 1ns/1ps

module tb_mbist_af;

    reg clk;
    reg reset;
    reg start;

    wire busy;
    wire done;
    wire fail;

    wire [31:0] error_count;
    wire [7:0] fail_addr;

    integer detected;

    mbist_af_top #(
        .DATA_WIDTH(8),
        .ADDR_WIDTH(8),
        .DEPTH(256),

        .AF_ENABLE(1),
        .AF_ADDR(8'd10),
        .AF_ALIAS_ADDR(8'd20)
    ) dut (
        .clk(clk),
        .reset(reset),
        .start(start),

        .busy(busy),
        .done(done),
        .fail(fail),

        .error_count(error_count),
        .fail_addr(fail_addr)
    );

    // 100 MHz clock
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin

        $dumpfile("waves/mbist_af_test.vcd");
        $dumpvars(0, tb_mbist_af);

        reset = 1'b1;
        start = 1'b0;
        detected = 0;

        #20;
        reset = 1'b0;

        #20;
        start = 1'b1;

        #10;
        start = 1'b0;

        $display("");
        $display("========================================");
        $display("    ADDRESS DECODER FAULT TEST");
        $display("========================================");
        $display("Memory          : 256 x 8");
        $display("Algorithm       : March C-");
        $display("Fault Model     : Address aliasing");
        $display("Faulty Address  : 10");
        $display("Alias Address   : 20");
        $display("");

        wait(done);
        #1;

        $display("----------------------------------------");
        $display("MBIST RESULT    : %s", fail ? "FAIL" : "PASS");
        $display("ERROR COUNT     : %0d", error_count);
        $display("FIRST FAIL ADDR : %0d", fail_addr);
        $display("----------------------------------------");

        if (fail && error_count > 0 && fail_addr == 20) begin
            detected = 1;
            $display("DECODER FAULT   : DETECTED");
        end
        else begin
            $display("DECODER FAULT   : TEST FAILED");
        end

        $display("");

        if (detected) begin
            $display("========================================");
            $display(" ADDRESS FAULT TEST PASS");
            $display("========================================");
        end
        else begin
            $display("========================================");
            $display(" ADDRESS FAULT TEST FAILED");
            $display("========================================");
        end

        $display("");

        #20;
        $finish;
    end

    // Timeout
    initial begin
        #200000;
        $display("ERROR: ADDRESS FAULT TEST TIMEOUT!");
        $finish;
    end

endmodule
