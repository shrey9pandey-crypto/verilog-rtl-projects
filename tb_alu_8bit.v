`timescale 1ns/1ps

module tb_alu_8bit;
    reg  [7:0] a, b;
    reg  [2:0] op;
    wire [7:0] result;
    wire       zero;
    wire       carry;

    integer errors;

    alu_8bit dut (
        .a(a),
        .b(b),
        .op(op),
        .result(result),
        .zero(zero),
        .carry(carry)
    );

    task check_case;
        input [7:0] ta, tb;
        input [2:0] top;
        input [7:0] exp_res;
        input       exp_carry;
        begin
            a = ta; b = tb; op = top;
            #5;
            if (result !== exp_res || carry !== exp_carry || zero !== (exp_res == 8'd0)) begin
                $display("FAIL: a=%h b=%h op=%b -> got res=%h carry=%b zero=%b (exp res=%h carry=%b)",
                         a, b, op, result, carry, zero, exp_res, exp_carry);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        errors = 0;
        check_case(8'h10, 8'h22, 3'b000, 8'h32, 1'b0); // ADD
        check_case(8'hFF, 8'h01, 3'b000, 8'h00, 1'b1); // ADD carry
    
        check_case(8'h30, 8'h10, 3'b001, 8'h20, 1'b0); // SUB no borrow
        check_case(8'h10, 8'h20, 3'b001, 8'hF0, 1'b1); // SUB borrow
        check_case(8'hF0, 8'h0F, 3'b010, 8'h00, 1'b0); // AND
        check_case(8'hF0, 8'h0F, 3'b011, 8'hFF, 1'b0); // OR
        check_case(8'hAA, 8'hFF, 3'b100, 8'h55, 1'b0); // XOR
        check_case(8'hFE, 8'h01, 3'b101, 8'h01, 1'b0); // SLT (-2 < 1)

        if (errors == 0)
            $display("PASS: All ALU test cases matched.");
        else
            $display("FAIL: %0d errors found.", errors);
        $finish;
    end
endmodule