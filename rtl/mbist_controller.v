
`timescale 1ns/1ps

module mbist_controller #(
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 8,
    parameter DEPTH = 256
)(
    input wire clk,
    input wire reset,
    input wire start,

    output reg mem_cs,
    output reg mem_we,
    output reg [ADDR_WIDTH-1:0] mem_addr,
    output reg [DATA_WIDTH-1:0] mem_data_in,
    input wire [DATA_WIDTH-1:0] mem_data_out,

    output reg busy,
    output reg done,
    output reg fail,
    output reg [31:0] error_count,
    output reg [ADDR_WIDTH-1:0] fail_addr
);

    localparam IDLE       = 4'd0;
    localparam P0_WRITE  = 4'd1;
    localparam P1_READ   = 4'd2;
    localparam P1_CHECK  = 4'd3;
    localparam P2_READ   = 4'd4;
    localparam P2_CHECK  = 4'd5;
    localparam P3_READ   = 4'd6;
    localparam P3_CHECK  = 4'd7;
    localparam P4_READ   = 4'd8;
    localparam P4_CHECK  = 4'd9;
    localparam P5_READ   = 4'd10;
    localparam P5_CHECK  = 4'd11;
    localparam FINISH    = 4'd12;

    reg [3:0] state;
    reg [ADDR_WIDTH-1:0] addr;

    localparam [ADDR_WIDTH-1:0] LAST_ADDR = DEPTH - 1;

    // Memory interface control
    always @(*) begin
        mem_cs = 1'b0;
        mem_we = 1'b0;
        mem_addr = addr;
        mem_data_in = {DATA_WIDTH{1'b0}};

        case (state)

            P0_WRITE: begin
                mem_cs = 1'b1;
                mem_we = 1'b1;
                mem_data_in = {DATA_WIDTH{1'b0}};
            end

            P1_READ: begin
                mem_cs = 1'b1;
                mem_we = 1'b0;
            end

            P1_CHECK: begin
                mem_cs = 1'b1;
                mem_we = 1'b1;
                mem_data_in = {DATA_WIDTH{1'b1}};
            end

            P2_READ: begin
                mem_cs = 1'b1;
                mem_we = 1'b0;
            end

            P2_CHECK: begin
                mem_cs = 1'b1;
                mem_we = 1'b1;
                mem_data_in = {DATA_WIDTH{1'b0}};
            end

            P3_READ: begin
                mem_cs = 1'b1;
                mem_we = 1'b0;
            end

            P3_CHECK: begin
                mem_cs = 1'b1;
                mem_we = 1'b1;
                mem_data_in = {DATA_WIDTH{1'b1}};
            end

            P4_READ: begin
                mem_cs = 1'b1;
                mem_we = 1'b0;
            end

            P4_CHECK: begin
                mem_cs = 1'b1;
                mem_we = 1'b1;
                mem_data_in = {DATA_WIDTH{1'b0}};
            end

            P5_READ: begin
                mem_cs = 1'b1;
                mem_we = 1'b0;
            end

            default: begin
                mem_cs = 1'b0;
                mem_we = 1'b0;
            end

        endcase
    end

    // MBIST controller state machine
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state <= IDLE;
            addr <= {ADDR_WIDTH{1'b0}};

            busy <= 1'b0;
            done <= 1'b0;
            fail <= 1'b0;

            error_count <= 32'd0;
            fail_addr <= {ADDR_WIDTH{1'b0}};
        end
        else begin

            case (state)

                IDLE: begin
                    busy <= 1'b0;

                    if (start) begin
                        state <= P0_WRITE;
                        addr <= {ADDR_WIDTH{1'b0}};

                        busy <= 1'b1;
                        done <= 1'b0;
                        fail <= 1'b0;

                        error_count <= 32'd0;
                        fail_addr <= {ADDR_WIDTH{1'b0}};
                    end
                end

                // March element 1: ↑(w0)
                P0_WRITE: begin
                    if (addr == LAST_ADDR) begin
                        addr <= {ADDR_WIDTH{1'b0}};
                        state <= P1_READ;
                    end
                    else begin
                        addr <= addr + 1'b1;
                    end
                end

                // March element 2: ↑(r0,w1)
                P1_READ: begin
                    state <= P1_CHECK;
                end

                P1_CHECK: begin
                    if (mem_data_out !== {DATA_WIDTH{1'b0}}) begin
                        if (error_count == 0)
                            fail_addr <= addr;

                        error_count <= error_count + 1'b1;
                    end

                    if (addr == LAST_ADDR) begin
                        addr <= {ADDR_WIDTH{1'b0}};
                        state <= P2_READ;
                    end
                    else begin
                        addr <= addr + 1'b1;
                        state <= P1_READ;
                    end
                end

                // March element 3: ↑(r1,w0)
                P2_READ: begin
                    state <= P2_CHECK;
                end

                P2_CHECK: begin
                    if (mem_data_out !== {DATA_WIDTH{1'b1}}) begin
                        if (error_count == 0)
                            fail_addr <= addr;

                        error_count <= error_count + 1'b1;
                    end

                    if (addr == LAST_ADDR) begin
                        addr <= LAST_ADDR;
                        state <= P3_READ;
                    end
                    else begin
                        addr <= addr + 1'b1;
                        state <= P2_READ;
                    end
                end

                // March element 4: ↓(r0,w1)
                P3_READ: begin
                    state <= P3_CHECK;
                end

                P3_CHECK: begin
                    if (mem_data_out !== {DATA_WIDTH{1'b0}}) begin
                        if (error_count == 0)
                            fail_addr <= addr;

                        error_count <= error_count + 1'b1;
                    end

                    if (addr == 0) begin
                        addr <= LAST_ADDR;
                        state <= P4_READ;
                    end
                    else begin
                        addr <= addr - 1'b1;
                        state <= P3_READ;
                    end
                end

                // March element 5: ↓(r1,w0)
                P4_READ: begin
                    state <= P4_CHECK;
                end

                P4_CHECK: begin
                    if (mem_data_out !== {DATA_WIDTH{1'b1}}) begin
                        if (error_count == 0)
                            fail_addr <= addr;

                        error_count <= error_count + 1'b1;
                    end

                    if (addr == 0) begin
                        addr <= {ADDR_WIDTH{1'b0}};
                        state <= P5_READ;
                    end
                    else begin
                        addr <= addr - 1'b1;
                        state <= P4_READ;
                    end
                end

                // March element 6: ↑(r0)
                P5_READ: begin
                    state <= P5_CHECK;
                end

                P5_CHECK: begin
                    if (mem_data_out !== {DATA_WIDTH{1'b0}}) begin
                        if (error_count == 0)
                            fail_addr <= addr;

                        error_count <= error_count + 1'b1;
                    end

                    if (addr == LAST_ADDR) begin
                        state <= FINISH;
                    end
                    else begin
                        addr <= addr + 1'b1;
                        state <= P5_READ;
                    end
                end

                FINISH: begin
                    busy <= 1'b0;
                    done <= 1'b1;

                    if (error_count != 0)
                        fail <= 1'b1;
                    else
                        fail <= 1'b0;

                    state <= IDLE;
                end

                default: begin
                    state <= IDLE;
                end

            endcase
        end
    end

endmodule
