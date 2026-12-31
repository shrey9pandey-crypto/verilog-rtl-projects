module uart_tx (
    input  wire       clk,
    input  wire       rst,       // synchronous active-high reset
    input  wire       tx_start,  // start transmission when not busy
    input  wire       baud_tick, // 1-cycle pulse per bit period
    input  wire [7:0] tx_data,
    output reg        tx,        // serial output (idle = 1)
    output reg        busy
);
    localparam [1:0] IDLE  = 2'd0,
                     START = 2'd1,
                     DATA  = 2'd2,
                     STOP  = 2'd3;

    reg [1:0] state;
    reg [7:0] shift_reg;
    reg [2:0] bit_idx;

    always @(posedge clk) begin
        if (rst) begin
            state     <= IDLE;
            shift_reg <= 8'd0;
            bit_idx   <= 3'd0;
            tx        <= 1'b1;
            busy      <= 1'b0;
        end else begin
            case (state)
                IDLE: begin
                    tx   <= 1'b1;
                    busy <= 1'b0;
                    if (tx_start) begin
                        shift_reg <= tx_data;
                        bit_idx   <= 3'd0;
                        state     <= START;
                        busy      <= 1'b1;
                    end
                end

                START: begin
                    tx   <= 1'b0;
                    busy <= 1'b1;
                    if (baud_tick) begin
                        state <= DATA;
                    end
                end

                DATA: begin
                    tx   <= shift_reg[bit_idx];
                    busy <= 1'b1;
                    if (baud_tick) begin
                        if (bit_idx == 3'd7) begin
                            state <= STOP;
                        end else begin
                            bit_idx <= bit_idx + 3'd1;
                        end
                    end
                end

                STOP: begin
                    tx   <= 1'b1;
                    busy <= 1'b1;
                    if (baud_tick) begin
                        state <= IDLE;
                        busy  <= 1'b0;
                    end
                end

                default: begin
                    state <= IDLE;
                    tx    <= 1'b1;
                    busy  <= 1'b0;
                end
            endcase
        end
    end
endmodule