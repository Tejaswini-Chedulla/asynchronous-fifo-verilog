`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/15/2026 10:09:50 PM
// Design Name: 
// Module Name: fifo_memory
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

module fifo_memory #(
    parameter DATA_WIDTH = 8,
    parameter FIFO_DEPTH = 64,
    parameter ADDR_WIDTH = 6
)(
    input                       wr_clk,
    input                       wr_en,
    input  [ADDR_WIDTH-1:0]     wr_addr,
    input  [DATA_WIDTH-1:0]     data_in,

    input                       rd_clk,
    input  [ADDR_WIDTH-1:0]     rd_addr,
    output reg [DATA_WIDTH-1:0] data_out
);

    reg [DATA_WIDTH-1:0] mem [0:FIFO_DEPTH-1];

    // Write operation
    always @(posedge wr_clk) begin
        if (wr_en)
            mem[wr_addr] <= data_in;
    end

    // Read operation
    always @(posedge rd_clk) begin
        data_out <= mem[rd_addr];
    end

endmodule
