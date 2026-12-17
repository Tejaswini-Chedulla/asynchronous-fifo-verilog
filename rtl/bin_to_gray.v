module bin_to_gray #(
    parameter PTR_WIDTH = 7
)(
    input  [PTR_WIDTH-1:0] binary,
    output [PTR_WIDTH-1:0] gray
);

    assign gray = binary ^ (binary >> 1);

endmodule