module alu_8bit (
    input  wire [7:0] a,
    input  wire [7:0] b,
    input  wire [2:0] op,     // 000:ADD, 001:SUB, 010:AND, 011:OR, 100:XOR, 101:SLT
    output reg  [7:0] result,
    output wire       zero,
    output reg        carry
);
    always @* begin
        result = 8'd0;
        carry  = 1'b0;
        case (op)
            3'b000: {carry, result} = {1'b0, a} + {1'b0, b};
            3'b001: {carry, result} = {1'b0, a} - {1'b0, b}; // carry=0 means borrow
            3'b010: result = a & b;
            3'b011: result = a | b;
            3'b100: result = a ^ b;
            3'b101: result = ($signed(a) < $signed(b)) ? 8'd1 : 8'd0;
            default: result = 8'd0;
        endcase
    end

    assign zero = (result == 8'd0);
endmodule