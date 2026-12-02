
`timescale 1ns/1ps

module tb_rtl_vs_gate;

    reg clk = 0;
    always #5 clk = ~clk;

    reg rst_n = 0;
    reg en = 0;
    reg load_w = 0;
    reg scan_en = 0;
    reg scan_in = 0;

    reg [7:0] a0 = 0, a1 = 0, a2 = 0, a3 = 0;
    reg [7:0] b0 = 0, b1 = 0, b2 = 0, b3 = 0;

    wire [319:0] rtl_acc, gate_acc;
    wire rtl_scan_out, gate_scan_out;

    integer errors = 0;
    integer cycles = 0;
    integer k;

    top_accelerator_rtl #(.FAULT_ENABLE(0)) rtl_dut (
        .clk(clk), .rst_n(rst_n), .en(en),
        .load_w(load_w), .scan_en(scan_en),
        .scan_in(scan_in), .scan_out(rtl_scan_out),
        .a0(a0), .a1(a1), .a2(a2), .a3(a3),
        .b0(b0), .b1(b1), .b2(b2), .b3(b3),
        .acc00(rtl_acc[19:0]),    .acc01(rtl_acc[39:20]),
        .acc02(rtl_acc[59:40]),   .acc03(rtl_acc[79:60]),
        .acc10(rtl_acc[99:80]),   .acc11(rtl_acc[119:100]),
        .acc12(rtl_acc[139:120]), .acc13(rtl_acc[159:140]),
        .acc20(rtl_acc[179:160]), .acc21(rtl_acc[199:180]),
        .acc22(rtl_acc[219:200]), .acc23(rtl_acc[239:220]),
        .acc30(rtl_acc[259:240]), .acc31(rtl_acc[279:260]),
        .acc32(rtl_acc[299:280]), .acc33(rtl_acc[319:300])
    );

    top_accelerator gate_dut (
        .clk(clk), .rst_n(rst_n), .en(en),
        .load_w(load_w), .scan_en(scan_en),
        .scan_in(scan_in), .scan_out(gate_scan_out),
        .a0(a0), .a1(a1), .a2(a2), .a3(a3),
        .b0(b0), .b1(b1), .b2(b2), .b3(b3),
        .acc00(gate_acc[19:0]),    .acc01(gate_acc[39:20]),
        .acc02(gate_acc[59:40]),   .acc03(gate_acc[79:60]),
        .acc10(gate_acc[99:80]),   .acc11(gate_acc[119:100]),
        .acc12(gate_acc[139:120]), .acc13(gate_acc[159:140]),
        .acc20(gate_acc[179:160]), .acc21(gate_acc[199:180]),
        .acc22(gate_acc[219:200]), .acc23(gate_acc[239:220]),
        .acc30(gate_acc[259:240]), .acc31(gate_acc[279:260]),
        .acc32(gate_acc[299:280]), .acc33(gate_acc[319:300])
    );

    // Compare after each positive clock edge.
    always @(posedge clk) begin
        #1;
        if (rst_n) begin
            cycles = cycles + 1;
            for (k = 0; k < 16; k = k + 1) begin
                if (rtl_acc[k*20 +: 20] !== gate_acc[k*20 +: 20]) begin
                    $display("MISMATCH cycle=%0d PE=%0d RTL=%h GATE=%h",
                        cycles, k,
                        rtl_acc[k*20 +: 20],
                        gate_acc[k*20 +: 20]);
                    errors = errors + 1;
                end
            end
            if (rtl_scan_out !== gate_scan_out) begin
                $display("SCAN MISMATCH cycle=%0d", cycles);
                errors = errors + 1;
            end
        end
    end

    initial begin
        repeat (3) @(negedge clk);
        rst_n = 1;
        en = 1;
        load_w = 1;

        repeat (8) begin
            @(negedge clk);
            b0 = $random; b1 = $random;
            b2 = $random; b3 = $random;
        end

        @(negedge clk);
        load_w = 0;

        repeat (40) begin
            @(negedge clk);
            a0 = $random; a1 = $random;
            a2 = $random; a3 = $random;
            b0 = $random; b1 = $random;
            b2 = $random; b3 = $random;
        end

        @(negedge clk);
        en = 0;
        repeat (3) @(negedge clk);

        scan_en = 1;
        repeat (320) begin
            @(negedge clk);
            scan_in = $random;
        end

        @(negedge clk);
        scan_en = 0;

        if (errors == 0)
            $display("PASS: RTL and gate-level outputs match across %0d checked cycles", cycles);
        else
            $display("FAIL: %0d mismatches across %0d cycles", errors, cycles);

        $finish;
    end

endmodule
