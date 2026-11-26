
`timescale 1ns/1ps

module sram_model #(
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 8,
    parameter DEPTH = 256,

    // Fault 1 configuration
    parameter FAULT_ENABLE = 0,
    parameter FAULT_ADDR = 8'd10,
    parameter FAULT_BIT = 0,
    parameter FAULT_STUCK_VALUE = 0,

    // Fault 2 configuration
    parameter FAULT2_ENABLE = 0,
    parameter FAULT2_ADDR = 8'd20,
    parameter FAULT2_BIT = 3,
    parameter FAULT2_STUCK_VALUE = 1
)(
    input wire clk,
    input wire cs,
    input wire we,

    input wire [ADDR_WIDTH-1:0] addr,
    input wire [DATA_WIDTH-1:0] data_in,

    output reg [DATA_WIDTH-1:0] data_out
);

    // SRAM storage
    reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    reg [DATA_WIDTH-1:0] read_value;

    always @(posedge clk) begin

        if (cs) begin

            // WRITE OPERATION
            if (we) begin

                mem[addr] <= data_in;

            end

            // READ OPERATION
            else begin

                read_value = mem[addr];

                // FAULT 1
                if (FAULT_ENABLE && addr == FAULT_ADDR) begin

                    if (FAULT_STUCK_VALUE == 1)
                        read_value[FAULT_BIT] = 1'b1;
                    else
                        read_value[FAULT_BIT] = 1'b0;

                end

                // FAULT 2
                if (FAULT2_ENABLE && addr == FAULT2_ADDR) begin

                    if (FAULT2_STUCK_VALUE == 1)
                        read_value[FAULT2_BIT] = 1'b1;
                    else
                        read_value[FAULT2_BIT] = 1'b0;

                end

                data_out <= read_value;

            end

        end

    end

endmodule

