
`timescale 1ns/1ps

module sram_model_tf #(
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 8,
    parameter DEPTH = 256,

    parameter TF_ENABLE = 1,
    parameter [ADDR_WIDTH-1:0] TF_ADDR = 8'd10,
    parameter integer TF_BIT = 0,

    // 1 = Block 0-to-1 transition
    // 0 = Block 1-to-0 transition
    parameter TF_DIRECTION = 1
)(
    input wire clk,
    input wire cs,
    input wire we,

    input wire [ADDR_WIDTH-1:0] addr,
    input wire [DATA_WIDTH-1:0] data_in,

    output reg [DATA_WIDTH-1:0] data_out
);

    reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    reg [DATA_WIDTH-1:0] write_value;

    always @(posedge clk) begin

        if (cs) begin

            if (we) begin

                // Start with the requested write data
                write_value = data_in;

                // Apply transition fault to selected cell
                if (TF_ENABLE && (addr == TF_ADDR)) begin

                    // Block 0-to-1 transition
                    if (TF_DIRECTION == 1) begin

                        if ((mem[addr][TF_BIT] == 1'b0) &&
                            (data_in[TF_BIT] == 1'b1)) begin

                            write_value[TF_BIT] = 1'b0;

                        end

                    end

                    // Block 1-to-0 transition
                    else begin

                        if ((mem[addr][TF_BIT] == 1'b1) &&
                            (data_in[TF_BIT] == 1'b0)) begin

                            write_value[TF_BIT] = 1'b1;

                        end

                    end

                end

                mem[addr] <= write_value;

            end

            else begin

                // Synchronous memory read
                data_out <= mem[addr];

            end

        end

    end

endmodule
