
`timescale 1ns/1ps

module tb_sram;

    reg clk;
    reg cs;
    reg we;
    reg [7:0] addr;
    reg [7:0] data_in;

    wire [7:0] data_out;

    integer errors;

    sram_model uut (
        .clk(clk),
        .cs(cs),
        .we(we),
        .addr(addr),
        .data_in(data_in),
        .data_out(data_out)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Memory write task
    task write_mem;
        input [7:0] address;
        input [7:0] value;
        begin
            @(negedge clk);
            cs = 1;
            we = 1;
            addr = address;
            data_in = value;

            @(posedge clk);
            #1;

            $display("WRITE: ADDR=%0d DATA=%h",
                     address, value);
        end
    endtask

    // Memory read and comparison task
    task read_check;
        input [7:0] address;
        input [7:0] expected;
        begin
            @(negedge clk);
            cs = 1;
            we = 0;
            addr = address;

            @(posedge clk);
            #1;

            if (data_out === expected) begin
                $display("PASS: ADDR=%0d DATA=%h",
                         address, data_out);
            end
            else begin
                $display("FAIL: ADDR=%0d EXPECTED=%h ACTUAL=%h",
                         address, expected, data_out);
                errors = errors + 1;
            end
        end
    endtask

    initial begin

        $dumpfile("waves/sram_test.vcd");
        $dumpvars(0, tb_sram);

        cs = 0;
        we = 0;
        addr = 0;
        data_in = 0;
        errors = 0;

        $display("--------------------------------");
        $display("   MULTI-ADDRESS SRAM TEST");
        $display("--------------------------------");

        // Write operations
        write_mem(8'd0,   8'hAA);
        write_mem(8'd1,   8'h55);
        write_mem(8'd10,  8'hA5);
        write_mem(8'd255, 8'h3C);

        // Read operations
        read_check(8'd0,   8'hAA);
        read_check(8'd1,   8'h55);
        read_check(8'd10,  8'hA5);
        read_check(8'd255, 8'h3C);

        cs = 0;

        $display("--------------------------------");

        if (errors == 0)
            $display("FINAL RESULT: ALL TESTS PASSED");
        else
            $display("FINAL RESULT: %0d ERRORS", errors);

        $display("--------------------------------");

        #10;
        $finish;

    end

endmodule
