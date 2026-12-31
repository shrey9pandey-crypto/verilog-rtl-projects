`timescale 1ns/1ps

module tb_counter_4bit;
    reg        clk;
    reg        rst;
    reg        en;
    wire [3:0] count;

    integer errors;
    integer i;
    reg [3:0] expected;

    counter_4bit dut (
        .clk(clk),
        .rst(rst),
        .en(en),
        .count(count)
    );

    always #5 clk = ~clk; // 10ns clock period

    initial begin
        clk = 0;
        rst = 1;
        en  = 0;
        errors = 0;

        // Reset check
        @(posedge clk);
        #1;
        if (count !== 4'd0) begin
            $display("FAIL: reset expected 0, got %h", count);
            errors = errors + 1;
        end

        // Hold check while en = 0
        rst = 0;
        en  = 0;
        repeat (2) begin
            @(posedge clk);
            #1;
            if (count !== 4'd0) begin
                $display("FAIL: hold expected 0, got %h", count);
                errors = errors + 1;
            end
        end

        // Count 1..15 and wrap around to 0
        en = 1;
        expected = 4'd0;
        for (i = 0; i < 18; i = i + 1) begin
            expected = expected + 4'd1; // wraps at 4'hF -> 4'h0
            @(posedge clk);
            #1;
            if (count !== expected) begin
                $display("FAIL: step %0d expected %h, got %h", i, expected, count);
                errors = errors + 1;
            end
        end

        // Mid-run reset check
        rst = 1;
        @(posedge clk);
        #1;
        if (count !== 4'd0) begin
            $display("FAIL: mid-run reset expected 0, got %h", count);
            errors = errors + 1;
        end

        if (errors == 0)
            $display("PASS: All 4-bit counter checks matched.");
        else
            $display("FAIL: %0d errors found.", errors);
        $finish;
    end
endmodule