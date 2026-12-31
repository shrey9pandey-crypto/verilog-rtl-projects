module traffic_light_fsm #(
    parameter GREEN_CYCLES  = 4,
    parameter YELLOW_CYCLES = 2,
    parameter RED_CYCLES    = 4
)(
    input  wire       clk,
    input  wire       rst,     // synchronous active-high reset
    input  wire       en,      // enable state timer
    output reg  [1:0] state,
    output reg  [2:0] light    // {R, Y, G}
);
    localparam S_GREEN  = 2'd0,
               S_YELLOW = 2'd1,
               S_RED    = 2'd2;

    reg [3:0] timer;

    always @(posedge clk) begin
        if (rst) begin
            state <= S_RED;
            timer <= 4'd0;
        end else if (en) begin
            case (state)
                S_GREEN: begin
                    if (timer + 4'd1 >= GREEN_CYCLES) begin
                        state <= S_YELLOW;
                        timer <= 4'd0;
                    end else begin
                        timer <= timer + 4'd1;
                    end
                end
                S_YELLOW: begin
                    if (timer + 4'd1 >= YELLOW_CYCLES) begin
                        state <= S_RED;
                        timer <= 4'd0;
                    end else begin
                        timer <= timer + 4'd1;
                    end
                end
                S_RED: begin
                    if (timer + 4'd1 >= RED_CYCLES) begin
                        state <= S_GREEN;
                        timer <= 4'd0;
                    end else begin
                        timer <= timer + 4'd1;
                    end
                end
                default: begin
                    state <= S_RED;
                    timer <= 4'd0;
                end
            endcase
        end
    end

    always @(*) begin
        case (state)
            S_GREEN:  light = 3'b001;
            S_YELLOW: light = 3'b010;
            S_RED:    light = 3'b100;
            default:  light = 3'b100;
        endcase
    end
endmodule