`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/15/2026 10:13:01 PM
// Design Name: 
// Module Name: async_fifo_tb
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

module async_fifo_tb;

    parameter DATA_WIDTH = 8;
    parameter ADDR_WIDTH = 6;
    parameter FIFO_DEPTH = (1 << ADDR_WIDTH);

    reg wr_clk;
    reg rd_clk;
    reg rst_n;

    reg wr_en;
    reg rd_en;

    reg [DATA_WIDTH-1:0] data_in;

    wire [DATA_WIDTH-1:0] data_out;
    wire full;
    wire empty;

    integer i;
    integer errors;

    // DUT Instantiation
    async_fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) DUT (
        .wr_clk(wr_clk),
        .rd_clk(rd_clk),
        .rst_n(rst_n),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .data_in(data_in),
        .data_out(data_out),
        .full(full),
        .empty(empty)
    );

    // Write clock: 200 MHz
    initial begin
        wr_clk = 0;
        forever #2.5 wr_clk = ~wr_clk;
    end

    // Read clock: 100 MHz
    initial begin
        rd_clk = 0;
        forever #5 rd_clk = ~rd_clk;
    end

    // Test sequence
    initial begin

        rst_n = 0;
        wr_en = 0;
        rd_en = 0;
        data_in = 0;
        errors = 0;

        // Reset
        #20;
        rst_n = 1;

        $display("--------------------------------");
        $display(" ASYNCHRONOUS FIFO VERIFICATION ");
        $display("--------------------------------");

        // Test 1: Reset verification
        #20;

        if (empty == 1 && full == 0)
            $display("TEST 1 PASSED: Reset");
        else begin
            $display("TEST 1 FAILED: Reset");
            errors = errors + 1;
        end

        // Test 2: Write FIFO
        for (i = 0; i < FIFO_DEPTH; i = i + 1) begin

            @(negedge wr_clk);

            if (full) begin
                $display("ERROR: FIFO became full early");
                errors = errors + 1;
            end

            wr_en = 1;
            data_in = i + 8'h10;

            @(posedge wr_clk);
            #1;

        end

        @(negedge wr_clk);
        wr_en = 0;

        // Wait for full flag
        wait(full == 1);

        $display("TEST 2 PASSED: FIFO filled");

        // Test 3: Overflow protection
        @(negedge wr_clk);
        wr_en = 1;
        data_in = 8'hFF;

        @(posedge wr_clk);
        #1;

        if (full)
            $display("TEST 3 PASSED: Overflow prevented");
        else begin
            $display("TEST 3 FAILED: Overflow protection");
            errors = errors + 1;
        end

        @(negedge wr_clk);
        wr_en = 0;

        // Test 4: Read FIFO and check data
        for (i = 0; i < FIFO_DEPTH; i = i + 1) begin

            wait(empty == 0);

            @(negedge rd_clk);
            rd_en = 1;

            @(posedge rd_clk);
            #1;

            if (data_out === (i + 8'h10))
                $display("READ %0d PASSED: %h",
                         i, data_out);
            else begin
                $display("READ %0d FAILED: Expected %h Got %h",
                         i, (i + 8'h10), data_out);
                errors = errors + 1;
            end

            @(negedge rd_clk);
            rd_en = 0;

        end

        // Wait for empty flag
        wait(empty == 1);

        $display("TEST 4 PASSED: FIFO read completed");

        // Test 5: Underflow protection
        @(negedge rd_clk);
        rd_en = 1;

        @(posedge rd_clk);
        #1;

        if (empty)
            $display("TEST 5 PASSED: Underflow prevented");
        else begin
            $display("TEST 5 FAILED: Underflow protection");
            errors = errors + 1;
        end

        @(negedge rd_clk);
        rd_en = 0;

        // Final result
        #20;

        $display("--------------------------------");

        if (errors == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("TEST FAILED: %0d errors", errors);

        $display("--------------------------------");

        $finish;

    end

endmodule