
`timescale 1ns/1ps

module tb_scan_320;

    reg clk = 0;
    always #5 clk = ~clk;

    reg rst_n = 0;
    reg en = 0;
    reg load_w = 0;
    reg scan_en = 0;
    reg scan_in = 0;

    wire scan_out;

    reg [319:0] pattern;
    integer i;
    integer errors = 0;

    top_accelerator dut (
        .clk(clk),
        .rst_n(rst_n),
        .en(en),
        .load_w(load_w),
        .scan_en(scan_en),
        .scan_in(scan_in),
        .scan_out(scan_out),

        .a0(8'd0), .a1(8'd0),
        .a2(8'd0), .a3(8'd0),

        .b0(8'd0), .b1(8'd0),
        .b2(8'd0), .b3(8'd0)
    );

    initial begin
        // Alternating 0 and 1 pattern
        for (i = 0; i < 320; i = i + 1)
            pattern[i] = i % 2;

        // Reset
        repeat (2) @(negedge clk);
        rst_n = 1;
        scan_en = 1;

        // Shift 320 bits into the chain
        for (i = 0; i < 320; i = i + 1) begin
            @(negedge clk);
            scan_in = pattern[i];
        end

        // Allow final input bit to shift in
        @(posedge clk);
        #1;

        // Shift out and verify every bit
        for (i = 0; i < 320; i = i + 1) begin
            @(negedge clk);
            scan_in = 0;

            if (scan_out !== pattern[i]) begin
                $display("FAIL: bit %0d expected %b got %b",
                         i, pattern[i], scan_out);
                errors = errors + 1;
            end
        end

        if (errors == 0)
            $display("PASS: All 320 scan bits verified");
        else
            $display("FAIL: %0d scan errors", errors);

        $finish;
    end

endmodule
