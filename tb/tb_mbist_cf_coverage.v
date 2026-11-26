
`timescale 1ns/1ps

module tb_mbist_cf_coverage;

    parameter NUM_TESTS = 8;

    reg clk;
    reg reset;
    reg start;

    wire [NUM_TESTS-1:0] done;
    wire [NUM_TESTS-1:0] fail;

    wire [31:0] error_count [0:NUM_TESTS-1];
    wire [7:0] fail_addr [0:NUM_TESTS-1];

    integer i;
    integer detected_count;
    integer expected_aggr;
    integer expected_victim;
    integer expected_errors;

    genvar g;

    // Eight independent coupling fault instances
    generate
        for (g = 0; g < NUM_TESTS; g = g + 1) begin : GEN_CF

            localparam [7:0] AGGR_ADDR = 10 + (g * 20);
            localparam [7:0] VICTIM_ADDR = 20 + (g * 20);

            localparam integer VICTIM_BIT = g;

            mbist_cf_top #(
                .DATA_WIDTH(8),
                .ADDR_WIDTH(8),
                .DEPTH(256),

                .CF_ENABLE(1),
                .CF_AGGR_ADDR(AGGR_ADDR),
                .CF_VICTIM_ADDR(VICTIM_ADDR),
                .CF_BIT(VICTIM_BIT)
            ) dut (
                .clk(clk),
                .reset(reset),
                .start(start),

                .busy(),
                .done(done[g]),
                .fail(fail[g]),

                .error_count(error_count[g]),
                .fail_addr(fail_addr[g])
            );

        end
    endgenerate

    // 100 MHz clock
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin

        $dumpfile("waves/mbist_cf_coverage.vcd");
        $dumpvars(0, tb_mbist_cf_coverage);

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
        $display("  AUTOMATED COUPLING FAULT COVERAGE");
        $display("========================================");
        $display("Memory       : 256 x 8");
        $display("Algorithm    : March C-");
        $display("Faults       : %0d", NUM_TESTS);
        $display("");

        wait (&done);
        #1;

        $display("----------------------------------------");
        $display("TEST  AGGR  VICTIM  BIT  RESULT");
        $display("----------------------------------------");

        for (i = 0; i < NUM_TESTS; i = i + 1) begin

            expected_aggr = 10 + (i * 20);
            expected_victim = 20 + (i * 20);
            expected_errors = 2;

            if (fail[i] &&
                error_count[i] == expected_errors &&
                fail_addr[i] == expected_victim) begin

                detected_count = detected_count + 1;

                $display("%0d     %0d    %0d      %0d    DETECTED",
                         i + 1,
                         expected_aggr,
                         expected_victim,
                         i);

            end
            else begin

                $display("%0d     %0d    %0d      %0d    FAILED",
                         i + 1,
                         expected_aggr,
                         expected_victim,
                         i);

                $display("      Actual errors: %0d, first fail: %0d",
                         error_count[i], fail_addr[i]);

            end

        end

        $display("----------------------------------------");

        $display("Injected Faults  : %0d", NUM_TESTS);
        $display("Detected Faults  : %0d", detected_count);
        $display("Undetected Faults: %0d",
                 NUM_TESTS - detected_count);

        $display("Fault Coverage   : %0d%%",
                 (detected_count * 100) / NUM_TESTS);

        $display("");

        if (detected_count == NUM_TESTS) begin
            $display("========================================");
            $display(" COUPLING COVERAGE TEST PASS");
            $display("========================================");
        end
        else begin
            $display("========================================");
            $display(" COUPLING COVERAGE TEST FAILED");
            $display("========================================");
        end

        $display("");

        #20;
        $finish;
    end

    // Timeout protection
    initial begin
        #200000;
        $display("ERROR: COUPLING COVERAGE TIMEOUT!");
        $finish;
    end

endmodule
