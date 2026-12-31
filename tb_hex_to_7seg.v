`timescale 1ns/1ps

module tb_hex_to_7seg;
    reg  [3:0] hex;
    wire [6:0] seg;

    reg  [6:0] expected [0:15];
    integer i;
    integer errors;

    hex_to_7seg dut (
        .hex(hex),
        .seg(seg)
    );

    initial begin
        expected[4'h0] = 7'b0000001;
        expected[4'h1] = 7'b1001111;
        expected[4'h2] = 7'b0010010;
        expected[4'h3] = 7'b0000110;
        expected[4'h4] = 7'b1001100;
        expected[4'h5] = 7'b0100100;
        expected[4'h6] = 7'b0100000;
        expected[4'h7] = 7'b0001111;
        expected[4'h8] = 7'b0000000;
        expected[4'h9] = 7'b0000100;
        expected[4'hA] = 7'b0001000;
        expected[4'hB] = 7'b1100000;
        expected[4'hC] = 7'b0110001;
        expected[4'hD] = 7'b1000010;
        expected[4'hE] = 7'b0110000;
        expected[4'hF] = 7'b0111000;

        errors = 0;
        for (i = 0; i < 16; i = i + 1) begin
            hex = i[3:0];
            #1; // Allow combinational propagation
            if (seg !== expected[i]) begin
                $display("FAIL: hex=%h expected=%b got=%b", hex, expected[i], seg);
                errors = errors + 1;
            end
        end

        if (errors == 0)
            $display("PASS: All 16 hex-to-7seg vectors matched.");
        else
            $display("FAIL: %0d mismatches detected.", errors);

        $finish;
    end
endmodule
