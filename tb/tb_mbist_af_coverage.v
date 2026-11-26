
`timescale 1ns/1ps

module tb_mbist_af_coverage;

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
    integer expected_alias;
    integer expected_errors;

    genvar g;

    generate
        for (g = 0; g < NUM_TESTS; g = g + 1) begin : GEN_AF

            localparam [7:0] FAULT_ADDR = 10 + (g * 20);
            localparam [7:0] ALIAS_ADDR = 20 + (g * 20);

            mbist_af_top #(
                .DATA_WIDTH(8),
                .ADDR_WIDTH(8),
                .DEPTH(256),

                .AF_ENABLE(1),
                .AF_ADDR(FAULT_ADDR),
                .AF_ALIAS_ADDR(ALIAS_ADDR)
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
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin

        $dumpfile("waves/mbist_af_coverage.vcd");
        $dumpvars(0, tb_mbist_af_coverage);

        reset = 1;
        start = 0;
        detected_count = 0;

        #20;
        reset = 0;

        #20;
        start = 1;

        #10;
        start = 0;

        $display("");
        $display("========================================");
        $display(" AUTOMATED ADDRESS DECODER COVERAGE");
        $display("========================================");
        $display("Memory       : 256 x 8");
        $display("Algorithm    : March C-");
        $display("Faults       : %0d", NUM_TESTS);
        $display("");

        wait (&done);
        #1;

        $display("----------------------------------------");
        $display("TEST  FAULT_ADDR  ALIAS_ADDR  RESULT");
        $display("----------------------------------------");

        for (i = 0; i < NUM_TESTS; i = i + 1) begin

            expected_alias = 20 + (i * 20);
            expected_errors = 4;

            if (fail[i] &&
                error_count[i] == expected_errors &&
                fail_addr[i] == expected_alias) begin

                detected_count = detected_count + 1;

                $display("%0d     %0d          %0d          DETECTED",
                         i + 1,
                         10 + (i * 20),
                         expected_alias);

            end
            else begin

                $display("%0d     %0d          %0d          FAILED",
                         i + 1,
                         10 + (i * 20),
                         expected_alias);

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
            $display(" ADDRESS COVERAGE TEST PASS");
            $display("========================================");
        end
        else begin
            $display("========================================");
            $display(" ADDRESS COVERAGE TEST FAILED");
            $display("========================================");
        end

        $display("");

        #20;
        $finish;
    end

    // Timeout
    initial begin
        #200000;
        $display("ERROR: ADDRESS COVERAGE TIMEOUT!");
        $finish;
    end

endmodule
