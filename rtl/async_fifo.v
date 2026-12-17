`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/15/2026 10:10:57 PM
// Design Name: 
// Module Name: async_fifo
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module async_fifo #(
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 6
)(
    input                       wr_clk,
    input                       rd_clk,
    input                       rst_n,

    input                       wr_en,
    input                       rd_en,

    input  [DATA_WIDTH-1:0]     data_in,
    output reg [DATA_WIDTH-1:0] data_out,

    output reg                  full,
    output reg                  empty
);

    localparam PTR_WIDTH = ADDR_WIDTH + 1;
    localparam FIFO_DEPTH = (1 << ADDR_WIDTH);

    // FIFO Memory
    reg [DATA_WIDTH-1:0] mem [0:FIFO_DEPTH-1];

    // Binary and Gray pointers
    reg [PTR_WIDTH-1:0] wr_bin;
    reg [PTR_WIDTH-1:0] wr_gray;

    reg [PTR_WIDTH-1:0] rd_bin;
    reg [PTR_WIDTH-1:0] rd_gray;

    // Next pointer values
    wire [PTR_WIDTH-1:0] wr_bin_next;
    wire [PTR_WIDTH-1:0] wr_gray_next;

    wire [PTR_WIDTH-1:0] rd_bin_next;
    wire [PTR_WIDTH-1:0] rd_gray_next;

    // Synchronized Gray pointers
    (* ASYNC_REG = "TRUE" *) reg [PTR_WIDTH-1:0] rd_gray_sync1;
    (* ASYNC_REG = "TRUE" *) reg [PTR_WIDTH-1:0] rd_gray_sync2;

    (* ASYNC_REG = "TRUE" *) reg [PTR_WIDTH-1:0] wr_gray_sync1;
    (* ASYNC_REG = "TRUE" *) reg [PTR_WIDTH-1:0] wr_gray_sync2;

    // Next full and empty flags
    wire full_next;
    wire empty_next;

    // Pointer increment
    assign wr_bin_next =
        wr_bin + (wr_en && !full);

    assign rd_bin_next =
        rd_bin + (rd_en && !empty);

    // Binary to Gray conversion
    assign wr_gray_next =
        wr_bin_next ^ (wr_bin_next >> 1);

    assign rd_gray_next =
        rd_bin_next ^ (rd_bin_next >> 1);

    // FULL detection
    assign full_next =
        (wr_gray_next ==
        {~rd_gray_sync2[PTR_WIDTH-1:PTR_WIDTH-2],
          rd_gray_sync2[PTR_WIDTH-3:0]});

    // EMPTY detection
    assign empty_next =
        (rd_gray_next == wr_gray_sync2);

    // Write pointer logic
    always @(posedge wr_clk or negedge rst_n) begin
        if (!rst_n) begin
            wr_bin <= 0;
            wr_gray <= 0;
            full <= 0;
        end
        else begin
            wr_bin <= wr_bin_next;
            wr_gray <= wr_gray_next;
            full <= full_next;
        end
    end

    // Read pointer logic
    always @(posedge rd_clk or negedge rst_n) begin
        if (!rst_n) begin
            rd_bin <= 0;
            rd_gray <= 0;
            empty <= 1;
        end
        else begin
            rd_bin <= rd_bin_next;
            rd_gray <= rd_gray_next;
            empty <= empty_next;
        end
    end

    // Synchronize read pointer into write domain
    always @(posedge wr_clk or negedge rst_n) begin
        if (!rst_n) begin
            rd_gray_sync1 <= 0;
            rd_gray_sync2 <= 0;
        end
        else begin
            rd_gray_sync1 <= rd_gray;
            rd_gray_sync2 <= rd_gray_sync1;
        end
    end

    // Synchronize write pointer into read domain
    always @(posedge rd_clk or negedge rst_n) begin
        if (!rst_n) begin
            wr_gray_sync1 <= 0;
            wr_gray_sync2 <= 0;
        end
        else begin
            wr_gray_sync1 <= wr_gray;
            wr_gray_sync2 <= wr_gray_sync1;
        end
    end

    // FIFO Write Operation
    always @(posedge wr_clk) begin
        if (wr_en && !full)
            mem[wr_bin[ADDR_WIDTH-1:0]] <= data_in;
    end

    // FIFO Read Operation
    always @(posedge rd_clk or negedge rst_n) begin
        if (!rst_n)
            data_out <= 0;
        else if (rd_en && !empty)
            data_out <= mem[rd_bin[ADDR_WIDTH-1:0]];
    end

endmodule
