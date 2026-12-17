`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/15/2026 10:07:42 PM
// Design Name: 
// Module Name: read_pointer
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

module read_pointer #(
    parameter ADDR_WIDTH = 6,
    parameter PTR_WIDTH  = ADDR_WIDTH + 1
)(
    input                   rd_clk,
    input                   rst_n,
    input                   rd_en,
    input                   empty,

    output reg [PTR_WIDTH-1:0] rd_bin,
    output reg [PTR_WIDTH-1:0] rd_gray
);

    wire [PTR_WIDTH-1:0] rd_bin_next;
    wire [PTR_WIDTH-1:0] rd_gray_next;

    // Binary pointer increment
    assign rd_bin_next = rd_bin + (rd_en && !empty);

    // Binary to Gray conversion
    assign rd_gray_next = rd_bin_next ^ (rd_bin_next >> 1);

    // Sequential pointer update
    always @(posedge rd_clk or negedge rst_n) begin
        if (!rst_n) begin
            rd_bin  <= {PTR_WIDTH{1'b0}};
            rd_gray <= {PTR_WIDTH{1'b0}};
        end
        else begin
            rd_bin  <= rd_bin_next;
            rd_gray <= rd_gray_next;
        end
    end

endmodule
