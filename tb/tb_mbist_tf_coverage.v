
`timescale 1ns/1ps

module tb_mbist_tf_coverage;

    parameter NUM_TESTS = 16;

    reg clk;
    reg reset;
    reg start;

    wire [NUM_TESTS-1:0] busy;
    wire [NUM_TESTS-1:0] done;
    wire [NUM_TESTS-1:0] fail;

    wire [31:0] error_count [0:NUM_TESTS-1];
    wire [7:0] fail_addr [0:NUM_TESTS-1];

    integer i;
    integer detected_count;
    integer expected_addr;
    integer expected_errors;

    genvar g;

    // Generate 16 independent MBIST instances
    generate
        for (g = 0; g < NUM_TESTS; g = g + 1) begin : GEN_TF

            localparam [7:0] TEST_ADDR =
                10 + ((g / 2) * 10);

            localparam integer TEST_BIT = g / 2;

            // Even instances: 0-to-1
            // Odd instances : 1-to-0
            localparam TF_DIRECTION =
                (g % 2 == 0) ? 1 : 0;

            mbist_tf_top #(
                .DATA_WIDTH(8),
                .ADDR_WIDTH(8),
                .DEPTH(256),

                .TF_ENABLE(1),
                .TF_ADDR(TEST_ADDR),
                .TF_BIT(TEST_BIT),
                .TF_DIRECTION(TF_DIRECTION)
            ) dut (
                .clk(clk),
                .reset(reset),
                .start(start),

                .busy(busy[g]),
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

        $dumpfile("waves/mbist_tf_coverage.vcd");
        $dumpvars(0, tb_mbist_tf_coverage);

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
        $display("   AUTOMATED TRANSITION FAULT COVERAGE");
        $display("========================================");
        $display("Memory Size       : 256 x 8");
        $display("Algorithm         : March C-");
        $display("Transition Faults : %0d", NUM_TESTS);
        $display("");

        // Wait for all 16 MBIST controllers
        wait (&done);
        #1;

        $display("----------------------------------------");
        $display("TEST  ADDRESS  BIT  FAULT   RESULT");
        $display("----------------------------------------");

        for (i = 0; i < NUM_TESTS; i = i + 1) begin

            expected_addr = 10 + ((i / 2) * 10);
            expected_errors = 2;

            if (fail[i] &&
                error_count[i] == expected_errors &&
                fail_addr[i] == expected_addr) begin

                detected_count = detected_count + 1;

                if ((i % 2) == 0) begin
                    $display("%0d     %0d       %0d    0-to-1   DETECTED",
                             i + 1, expected_addr, i / 2);
                end
                else begin
                    $display("%0d     %0d       %0d    1-to-0   DETECTED",
                             i + 1, expected_addr, i / 2);
                end

            end
            else begin

                if ((i % 2) == 0) begin
                    $display("%0d     %0d       %0d    0-to-1   FAILED",
                             i + 1, expected_addr, i / 2);
                end
                else begin
                    $display("%0d     %0d       %0d    1-to-0   FAILED",
                             i + 1, expected_addr, i / 2);
                end

                $display("      Actual errors: %0d, first address: %0d",
                         error_count[i], fail_addr[i]);

            end

        end

        $display("----------------------------------------");

        $display("Injected Faults : %0d", NUM_TESTS);
        $display("Detected Faults : %0d", detected_count);
        $display("Undetected Faults: %0d",
                 NUM_TESTS - detected_count);

        $display("Fault Coverage  : %0d%%",
                 (detected_count * 100) / NUM_TESTS);

        $display("");

        if (detected_count == NUM_TESTS) begin
            $display("========================================");
            $display(" TRANSITION FAULT COVERAGE TEST PASS");
            $display("========================================");
        end
        else begin
            $display("========================================");
            $display(" TRANSITION FAULT COVERAGE TEST FAILED");
            $display("========================================");
        end

        $display("");
        $display("SIMULATION FINISHED");

        #20;
        $finish;
    end

    // Timeout protection
    initial begin
        #200000;
        $display("ERROR: TRANSITION COVERAGE TEST TIMEOUT!");
        $finish;
    end

endmodule
