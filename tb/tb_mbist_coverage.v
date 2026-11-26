
`timescale 1ns/1ps

module tb_mbist_coverage;

    parameter NUM_TESTS = 8;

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
    integer expected_errors;
    integer measured_cycles;
    integer total_operations;

    time start_time;
    time finish_time;

    real test_time_100mhz_us;
    real test_time_50mhz_us;
    real test_time_25mhz_us;

    genvar g;

    // Eight independent MBIST instances
    generate
        for (g = 0; g < NUM_TESTS; g = g + 1) begin : GEN_MBIST

            localparam [7:0] TEST_ADDR = 10 + (g * 10);
            localparam integer TEST_BIT = g % 8;
            localparam TEST_STUCK_VALUE = g % 2;

            mbist_top #(
                .DATA_WIDTH(8),
                .ADDR_WIDTH(8),
                .DEPTH(256),

                .FAULT_ENABLE(1),
                .FAULT_ADDR(TEST_ADDR),
                .FAULT_BIT(TEST_BIT),
                .FAULT_STUCK_VALUE(TEST_STUCK_VALUE),

                .FAULT2_ENABLE(0)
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

    // 100 MHz clock: 10 ns period
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin

        $dumpfile("waves/mbist_coverage.vcd");
        $dumpvars(0, tb_mbist_coverage);

        reset = 1'b1;
        start = 1'b0;

        detected_count = 0;
        measured_cycles = 0;
        total_operations = 256 * 10;

        start_time = 0;
        finish_time = 0;

        #20;
        reset = 1'b0;

        #20;
        start = 1'b1;

        // Record the exact clock edge at which MBIST starts
        @(posedge clk);
        start_time = $time;

        #5;
        start = 1'b0;

        $display("");
        $display("========================================");
        $display("       MBIST FAULT COVERAGE TEST");
        $display("========================================");
        $display("SRAM Size       : 256 x 8");
        $display("Algorithm       : March C-");
        $display("Fault Tests     : %0d", NUM_TESTS);
        $display("Memory Operations: %0d", total_operations);
        $display("");

        // Wait until all eight controllers finish
        wait (&done);

        // Capture completion time before the next clock
        finish_time = $time;

        // Calculate measured cycles
        measured_cycles = (finish_time - start_time) / 10;

        // Calculate equivalent test duration at different frequencies
        test_time_100mhz_us = measured_cycles * 0.01;
        test_time_50mhz_us  = measured_cycles * 0.02;
        test_time_25mhz_us  = measured_cycles * 0.04;

        #1;

        $display("----------------------------------------");
        $display("TEST   ADDRESS   BIT   FAULT   RESULT");
        $display("----------------------------------------");

        for (i = 0; i < NUM_TESTS; i = i + 1) begin

            if ((i % 2) == 0)
                expected_errors = 2;
            else
                expected_errors = 3;

            if (fail[i] &&
                error_count[i] == expected_errors &&
                fail_addr[i] == (10 + i * 10)) begin

                detected_count = detected_count + 1;

                if ((i % 2) == 0)
                    $display("%0d      %0d       %0d     SA0     DETECTED",
                             i + 1, 10 + i * 10, i % 8);
                else
                    $display("%0d      %0d       %0d     SA1     DETECTED",
                             i + 1, 10 + i * 10, i % 8);

            end
            else begin

                if ((i % 2) == 0)
                    $display("%0d      %0d       %0d     SA0     FAILED",
                             i + 1, 10 + i * 10, i % 8);
                else
                    $display("%0d      %0d       %0d     SA1     FAILED",
                             i + 1, 10 + i * 10, i % 8);

            end

        end

        $display("----------------------------------------");

        $display("Injected Faults : %0d", NUM_TESTS);
        $display("Detected Faults : %0d", detected_count);

        $display("Fault Coverage  : %0d%%",
                 (detected_count * 100) / NUM_TESTS);

        $display("");

        $display("========================================");
        $display("         TEST TIME ANALYSIS");
        $display("========================================");

        $display("Measured Cycles : %0d", measured_cycles);

        $display("Simulation Time : %0t ns", finish_time - start_time);

        $display("At 100 MHz      : %0.2f us",
                 test_time_100mhz_us);

        $display("At 50 MHz       : %0.2f us",
                 test_time_50mhz_us);

        $display("At 25 MHz       : %0.2f us",
                 test_time_25mhz_us);

        $display("");

        if (detected_count == NUM_TESTS) begin
            $display("========================================");
            $display("       FAULT COVERAGE TEST PASS");
            $display("========================================");
        end
        else begin
            $display("========================================");
            $display("       FAULT COVERAGE TEST FAILED");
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
        $display("ERROR: FAULT COVERAGE TEST TIMEOUT!");
        $finish;
    end

endmodule
