
`timescale 1ns/1ps

module tb_mbist;

    reg clk;
    reg reset;
    reg start;

    wire busy;
    wire done;
    wire fail;

    wire [31:0] error_count;
    wire [7:0] fail_addr;

    integer i;

    mbist_top #(
        .DATA_WIDTH(8),
        .ADDR_WIDTH(8),
        .DEPTH(256),

        .FAULT_ENABLE(1),
        .FAULT_ADDR(8'd10),
        .FAULT_BIT(0),
        .FAULT_STUCK_VALUE(1'b0),

        .FAULT2_ENABLE(1),
        .FAULT2_ADDR(8'd20),
        .FAULT2_BIT(3),
        .FAULT2_STUCK_VALUE(1'b1)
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

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin
        $dumpfile("waves/mbist_fault_test.vcd");
        $dumpvars(0, tb_mbist);

        reset = 1'b1;
        start = 1'b0;

        #20;
        reset = 1'b0;

        #20;
        start = 1'b1;

        #10;
        start = 1'b0;

        $display("");
        $display("====================================");
        $display("       MBIST MULTI-FAULT TEST");
        $display("====================================");
        $display("Memory       : 256 x 8 SRAM");
        $display("Algorithm    : March C-");
        $display("Fault 1      : SA0 at address 10, bit 0");
        $display("Fault 2      : SA1 at address 20, bit 3");
        $display("");

        wait(done == 1'b1);
        #1;

        $display("MBIST COMPLETED");
        $display("MBIST RESULT : %s", fail ? "FAIL" : "PASS");
        $display("ERROR COUNT  : %0d", error_count);
        $display("FIRST FAIL ADDRESS: %0d", fail_addr);

        if (fail && error_count == 5 && fail_addr == 20) begin
            $display("");
            $display("====================================");
            $display("       MULTI-FAULT TEST PASS");
            $display("====================================");
            $display("Both injected faults were detected.");
            $display("All expected mismatch events counted.");
            $display("First detected fault address verified.");
        end
        else begin
            $display("");
            $display("====================================");
            $display("       MULTI-FAULT TEST FAILED");
            $display("====================================");
            $display("Expected fail       : 1");
            $display("Actual fail         : %0d", fail);
            $display("Expected errors     : 5");
            $display("Actual errors       : %0d", error_count);
            $display("Expected first addr : 20");
            $display("Actual first addr   : %0d", fail_addr);
        end

        for (i = 0; i < 256; i = i + 1) begin
            if (dut.u_sram.mem[i] !== 8'h00)
                $display("Memory check warning: address %0d = %h",
                         i, dut.u_sram.mem[i]);
        end

        $display("");
        $display("SIMULATION FINISHED");

        #20;
        $finish;
    end

    initial begin
        #200000;
        $display("ERROR: MBIST simulation timeout!");
        $finish;
    end

endmodule
