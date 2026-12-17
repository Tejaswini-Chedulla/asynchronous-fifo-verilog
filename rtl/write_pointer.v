`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/15/2026 10:05:41 PM
// Design Name: 
// Module Name: write_pointer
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

module write_pointer #(
    parameter ADDR_WIDTH = 6,
    parameter PTR_WIDTH  = ADDR_WIDTH + 1
)(
    input                   wr_clk,
    input                   rst_n,
    input                   wr_en,
    input                   full,

    output reg [PTR_WIDTH-1:0] wr_bin,
    output reg [PTR_WIDTH-1:0] wr_gray
);

    wire [PTR_WIDTH-1:0] wr_bin_next;
    wire [PTR_WIDTH-1:0] wr_gray_next;

    // Binary pointer increment
    assign wr_bin_next = wr_bin + (wr_en && !full);

    // Binary to Gray conversion
    assign wr_gray_next = wr_bin_next ^ (wr_bin_next >> 1);

    // Sequential pointer update
    always @(posedge wr_clk or negedge rst_n) begin
        if (!rst_n) begin
            wr_bin  <= {PTR_WIDTH{1'b0}};
            wr_gray <= {PTR_WIDTH{1'b0}};
        end
        else begin
            wr_bin  <= wr_bin_next;
            wr_gray <= wr_gray_next;
        end
    end

endmodule
