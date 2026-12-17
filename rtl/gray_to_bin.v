`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/15/2026 10:02:56 PM
// Design Name: 
// Module Name: gray_to_bin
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


module gray_to_bin #(
    parameter PTR_WIDTH = 7
)(
    input  [PTR_WIDTH-1:0] gray,
    output reg [PTR_WIDTH-1:0] binary
);

    integer i;

    always @(*) begin
        binary[PTR_WIDTH-1] = gray[PTR_WIDTH-1];

        for (i = PTR_WIDTH-2; i >= 0; i = i-1) begin
            binary[i] = binary[i+1] ^ gray[i];
        end
    end

endmodule
