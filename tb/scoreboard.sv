class counter_scoreboard;
    logic [15:0] expected_counter;
    logic expected_overflow;
    mailbox #(counter_transaction) mnt2sb;

    function new(mailbox #(counter_transaction) mnt2sb);
        this.mnt2sb = mnt2sb;
        expected_counter = 16'h0000;
        expected_overflow = 1'b0;
    endfunction

    task run();
        forever begin
            counter_transaction tr;
            mnt2sb.get(tr);
            if (!tr.rst_n) begin
                expected_counter = 16'h0000;
            end else if (tr.enable) begin
                expected_counter++;
            end

            expected_overflow = tr.rst_n && tr.enable && (expected_counter == 16'hFFFF);

            if (tr.counter !== expected_counter) begin
                $display("FAIL: Counter mismatch! Expected: %h, Actual: %h", expected_counter, tr.counter);
            end
           //else begin
           //    $display("PASS: Counter matches expected value: %h", expected_counter);
           //end

            if (tr.overflow !== expected_overflow) begin
                $display("FAIL: Overflow mismatch! Expected: %b, Actual: %b", expected_overflow, tr.overflow);
            end
            //else begin
            //    $display("PASS: Overflow matches expected value: %b", expected_overflow);
            //end
            //$display("Counter: %h", tr.counter);
            //$display("Expected Counter: %h", expected_counter);
        end
    endtask

endclass