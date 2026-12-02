
`timescale 1ns/1ps

module tb_sa1_one #(
    parameter integer FAULT_PE = 0,
    parameter integer FAULT_BIT = 5
);

    reg clk = 0;
    always #5 clk = ~clk;

    reg rst_n = 0;
    reg en = 0;
    reg load_w = 0;
    reg scan_en = 0;
    reg scan_in = 0;

    wire golden_out;
    wire faulty_out;

    integer i;
    integer differences = 0;
    integer errors = 0;
    integer expected_position;

    top_accelerator #(
        .FAULT_ENABLE(0)
    ) golden (
        .clk(clk),
        .rst_n(rst_n),
        .en(en),
        .load_w(load_w),
        .scan_en(scan_en),
        .scan_in(scan_in),
        .scan_out(golden_out),
        .a0(8'd0), .a1(8'd0),
        .a2(8'd0), .a3(8'd0),
        .b0(8'd0), .b1(8'd0),
        .b2(8'd0), .b3(8'd0)
    );

    top_accelerator #(
        .FAULT_ENABLE(1),
        .FAULT_PE(FAULT_PE),
        .FAULT_BIT(FAULT_BIT)
    ) faulty (
        .clk(clk),
        .rst_n(rst_n),
        .en(en),
        .load_w(load_w),
        .scan_en(scan_en),
        .scan_in(scan_in),
        .scan_out(faulty_out),
        .a0(8'd0), .a1(8'd0),
        .a2(8'd0), .a3(8'd0),
        .b0(8'd0), .b1(8'd0),
        .b2(8'd0), .b3(8'd0)
    );

    initial begin
        if (FAULT_PE < 0 || FAULT_PE >= 16 ||
            FAULT_BIT < 0 || FAULT_BIT >= 20) begin
            $display("FAIL: Invalid fault location");
            $finish;
        end

        // Output order: PE15 first, PE0 last.
        // Within each PE: MSB first.
        expected_position =
            (15 - FAULT_PE) * 20 + (19 - FAULT_BIT);

        // Reset both designs.
        repeat (2) @(negedge clk);

        rst_n = 1;
        en = 1;
        load_w = 0;

        // One enabled functional update activates the fault.
        @(negedge clk);
        en = 0;
        scan_en = 1;
        scan_in = 0;

        // Compare all 320 scan bits.
        for (i = 0; i < 320; i = i + 1) begin
            #1;

            if (golden_out !== 1'b0) begin
                errors = errors + 1;
            end

            if (faulty_out !== golden_out)
                differences = differences + 1;

            if (i == expected_position) begin
                if (faulty_out !== 1'b1)
                    errors = errors + 1;
            end else begin
                if (faulty_out !== golden_out)
                    errors = errors + 1;
            end

            @(posedge clk);
            @(negedge clk);
        end

        if (errors == 0 && differences == 1)
            $display("PASS: PE=%0d BIT=%0d detected",
                     FAULT_PE, FAULT_BIT);
        else
            $display("FAIL: PE=%0d BIT=%0d differences=%0d errors=%0d",
                     FAULT_PE, FAULT_BIT,
                     differences, errors);

        $finish;
    end

endmodule
