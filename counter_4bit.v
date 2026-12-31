module counter_4bit (
    input  wire       clk,
    input  wire       rst,     // synchronous active-high reset
    input  wire       en,      // count enable
    output reg  [3:0] count
);
    always @(posedge clk) begin
        if (rst)
            count <= 4'd0;
        else if (en)
            count <= count + 4'd1;
    end
endmodule