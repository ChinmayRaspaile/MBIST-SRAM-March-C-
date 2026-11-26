
`timescale 1ns/1ps

module tb_mbist_cf;

    reg clk;
    reg reset;
    reg start;

    wire busy;
    wire done;
    wire fail;

    wire [31:0] error_count;
    wire [7:0] fail_addr;

    integer detected;

    // MBIST with one write-induced coupling fault
    mbist_cf_top #(
        .DATA_WIDTH(8),
        .ADDR_WIDTH(8),
        .DEPTH(256),

        .CF_ENABLE(1),
        .CF_AGGR_ADDR(8'd10),
        .CF_VICTIM_ADDR(8'd20),
        .CF_BIT(0)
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

        $dumpfile("waves/mbist_cf_test.vcd");
        $dumpvars(0, tb_mbist_cf);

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
        $display("       MBIST COUPLING FAULT TEST");
        $display("========================================");
        $display("Memory       : 256 x 8");
        $display("Algorithm    : March C-");
        $display("Fault Model  : Write-induced coupling");
        $display("Aggressor    : Address 10");
        $display("Victim       : Address 20");
        $display("Victim Bit   : 0");
        $display("");

        wait(done);
        #1;

        $display("----------------------------------------");
        $display("MBIST RESULT  : %s", fail ? "FAIL" : "PASS");
        $display("ERROR COUNT   : %0d", error_count);
        $display("FIRST FAIL ADDR: %0d", fail_addr);
        $display("----------------------------------------");

        if (fail && error_count == 2 && fail_addr == 20) begin
            detected = 1;
            $display("COUPLING FAULT : DETECTED");
        end
        else begin
            $display("COUPLING FAULT : TEST FAILED");
            $display("Expected error count: 2");
            $display("Expected first failure address: 20");
        end

        $display("");

        if (detected) begin
            $display("========================================");
            $display(" COUPLING FAULT TEST PASS");
            $display("========================================");
        end
        else begin
            $display("========================================");
            $display(" COUPLING FAULT TEST FAILED");
            $display("========================================");
        end

        $display("");

        #20;
        $finish;
    end

    // Simulation timeout
    initial begin
        #200000;
        $display("ERROR: COUPLING FAULT TEST TIMEOUT!");
        $finish;
    end

endmodule
