`timescale 1ns/1ps

module tb_traffic_light_fsm;
    reg        clk;
    reg        rst;
    reg        en;
    wire [1:0] state;
    wire [2:0] light;

    integer errors;
    integer i;

    traffic_light_fsm #(
        .GREEN_CYCLES(4),
        .YELLOW_CYCLES(2),
        .RED_CYCLES(4)
    ) dut (
        .clk(clk),
        .rst(rst),
        .en(en),
        .state(state),
        .light(light)
    );

    always #5 clk = ~clk; // 10ns clock

    task expect_now;
        input [1:0] exp_state;
        input [2:0] exp_light;
        input [8*20-1:0] label;
        begin
            #1;
            if (state !== exp_state || light !== exp_light) begin
                $display("FAIL [%0s]: state=%0d light=%b (exp state=%0d light=%b)",
                         label, state, light, exp_state, exp_light);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        clk = 0;
        rst = 1;
        en  = 0;
        errors = 0;

        // Reset check -> RED
        @(posedge clk);
        expect_now(2'd2, 3'b100, "reset");

        // Hold check while en = 0
        rst = 0;
        en  = 0;
        repeat (2) begin
            @(posedge clk);
            expect_now(2'd2, 3'b100, "hold_red");
        end

        // Enable: RED (3 cycles stay RED, 4th posedge transitions to GREEN)
        en = 1;
        for (i = 0; i < 3; i = i + 1) begin
            @(posedge clk);
            expect_now(2'd2, 3'b100, "red_phase");
        end
        @(posedge clk);
        expect_now(2'd0, 3'b001, "red_to_green");

        // GREEN (3 cycles stay GREEN, 4th posedge transitions to YELLOW)
        for (i = 0; i < 3; i = i + 1) begin
            @(posedge clk);
            expect_now(2'd0, 3'b001, "green_phase");
        end
        @(posedge clk);
        expect_now(2'd1, 3'b010, "green_to_yellow");

        // YELLOW (1 cycle stays YELLOW, 2nd posedge transitions to RED)
        @(posedge clk);
        expect_now(2'd1, 3'b010, "yellow_phase");
        @(posedge clk);
        expect_now(2'd2, 3'b100, "yellow_to_red");

        // Mid-run reset check
        rst = 1;
        @(posedge clk);
        expect_now(2'd2, 3'b100, "mid_reset");

        if (errors == 0)
            $display("PASS: All FSM traffic light checks matched.");
        else
            $display("FAIL: %0d errors found.", errors);
        $finish;
    end
endmodule
