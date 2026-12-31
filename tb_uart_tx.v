`timescale 1ns/1ps

module tb_uart_tx;
    reg        clk;
    reg        rst;
    reg        tx_start;
    reg        baud_tick;
    reg  [7:0] tx_data;
    wire       tx;
    wire       busy;

    integer errors;

    uart_tx dut (
        .clk(clk),
        .rst(rst),
        .tx_start(tx_start),
        .baud_tick(baud_tick),
        .tx_data(tx_data),
        .tx(tx),
        .busy(busy)
    );

    always #5 clk = ~clk; // 10ns clock

    task send_byte;
        input [7:0] byte_in;
        reg [7:0] rx_byte;
        integer b;
        begin
            // 1. Load byte & assert tx_start for 1 posedge (IDLE -> START)
            tx_data   = byte_in;
            tx_start  = 1'b1;
            baud_tick = 1'b0;
            @(posedge clk);
            #1;
            tx_start  = 1'b0;

            if (busy !== 1'b1) begin
                $display("FAIL: busy did not assert for 0x%h", byte_in);
                errors = errors + 1;
            end

            // 2. Advance 1 bit period -> START drives tx = 0, then moves to DATA
            baud_tick = 1'b1;
            @(posedge clk);
            #1;
            baud_tick = 1'b0;

            if (tx !== 1'b0) begin
                $display("FAIL: start bit expected 0, got %b", tx);
                errors = errors + 1;
            end

            // 3. Shift out 8 data bits (LSB first)
            rx_byte = 8'd0;
            for (b = 0; b < 8; b = b + 1) begin
                baud_tick = 1'b1;
                @(posedge clk);
                #1;
                baud_tick = 1'b0;
                rx_byte[b] = tx;
            end

            if (rx_byte !== byte_in) begin
                $display("FAIL: expected byte 0x%h, got 0x%h", byte_in, rx_byte);
                errors = errors + 1;
            end

            // 4. Advance 1 bit period -> STOP drives tx = 1
            baud_tick = 1'b1;
            @(posedge clk);
            #1;
            baud_tick = 1'b0;

            if (tx !== 1'b1) begin
                $display("FAIL: stop bit expected 1, got %b", tx);
                errors = errors + 1;
            end

            // 5. Complete STOP -> back to IDLE (busy = 0, tx = 1)
            baud_tick = 1'b1;
            @(posedge clk);
            #1;
            baud_tick = 1'b0;

            if (busy !== 1'b0 || tx !== 1'b1) begin
                $display("FAIL: did not return cleanly to IDLE (busy=%b tx=%b)", busy, tx);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        clk = 0;
        rst = 1;
        tx_start = 0;
        baud_tick = 0;
        tx_data = 8'h00;
        errors = 0;

        @(posedge clk);
        #1;
        rst = 0;
        if (tx !== 1'b1 || busy !== 1'b0) begin
            $display("FAIL: reset state mismatch (tx=%b busy=%b)", tx, busy);
            errors = errors + 1;
        end

        send_byte(8'hA5);
        send_byte(8'h3C);

        if (errors == 0)
            $display("PASS: All UART Tx frame checks matched.");
        else
            $display("FAIL: %0d errors found.", errors);
        $finish;
    end
endmodule
