
`timescale 1ns/1ps

module tb_sa1_detection;

    reg clk = 0;
    always #5 clk = ~clk;

    reg rst_n = 0;
    reg en = 0;
    reg load_w = 0;
    reg scan_en = 0;
    reg scan_in = 0;

    wire scan_out;

    integer i;
    integer detected = 0;
    integer errors = 0;
    reg expected;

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
        // Reset accumulators to zero.
        repeat (2) @(negedge clk);
        rst_n = 1;

        // Functional update with zero inputs.
        // Without the SA1 injection, all accumulators
        // should remain zero.
        @(negedge clk);
        en = 1;

        repeat (2) @(negedge clk);
        en = 0;

        // Begin scan-out.
        scan_en = 1;
        scan_in = 0;

        for (i = 0; i < 320; i = i + 1) begin
            #1;

            // Each 20-bit accumulator has bit 5 stuck high.
            // Scan order is MSB first.
            expected = ((i % 20) == 14);

            if (scan_out !== expected) begin
                $display("FAIL bit %0d: expected %b got %b",
                         i, expected, scan_out);
                errors = errors + 1;
            end

            if (expected && scan_out === 1'b1)
                detected = detected + 1;

            @(negedge clk);
        end

        $display("Injected SA1 locations: 16");
        $display("Detected SA1 locations: %0d", detected);

        if (errors == 0 && detected == 16)
            $display("PASS: All 16 injected SA1 faults observed");
        else
            $display("FAIL: SA1 detection test");

        $finish;
    end

endmodule
