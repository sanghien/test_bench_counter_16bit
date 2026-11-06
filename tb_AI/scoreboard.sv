`timescale 1ns/1ps

class counter_scoreboard;
    mailbox #(counter_transaction) mnt2sb;

    // RTL contract: overflow = enable && (counter == 16'hFFFF).
    // It is combinational, and is 0 immediately when enable becomes 0.
    logic [15:0] expected_counter = 16'h0000;
    logic expected_overflow = 1'b0;
    int unsigned total_samples = 0;
    int unsigned counter_errors = 0;
    int unsigned overflow_errors = 0;
    int unsigned wrap_events = 0;
    int unsigned reset_samples = 0;
    int unsigned hold_samples = 0;
    int unsigned overflow_assertions = 0;

    function new(mailbox #(counter_transaction) mnt2sb);
        this.mnt2sb = mnt2sb;
    endfunction

    task run();
        counter_transaction tr;
        logic [15:0] before_count;
        forever begin
            mnt2sb.get(tr);
            before_count = expected_counter;
            total_samples++;

            if (tr.rst_n === 1'b0) begin
                expected_counter = 16'h0000;
                reset_samples++;
            end
            else if (tr.rst_n === 1'b1 && tr.enable === 1'b1) begin
                expected_counter = before_count + 16'd1;
                if (before_count == 16'hFFFF) begin
                    wrap_events++;
                    $display("[SCB] WRAP: FFFF -> 0000 at sample %0d",
                             total_samples);
                end
            end
            else if (tr.rst_n === 1'b1 && tr.enable === 1'b0) begin
                hold_samples++;
            end
            else begin
                $error("[SCB] Unknown rst_n/enable at sample %0d", total_samples);
                counter_errors++;
                overflow_errors++;
                continue;
            end

            // Check the actual combinational specification from counter.sv.
            // In particular, HOLD_AT_FFFF must yield overflow=0.
            expected_overflow =
                (tr.enable === 1'b1 && expected_counter == 16'hFFFF);

            if (expected_overflow) overflow_assertions++;

            if (tr.counter !== expected_counter) begin
                counter_errors++;
                if (counter_errors <= 10)
                    $error("[SCB] COUNTER sample=%0d expected=%h actual=%h",
                           total_samples, expected_counter, tr.counter);
            end

            if (tr.overflow !== expected_overflow) begin
                overflow_errors++;
                if (overflow_errors <= 10)
                    $error("[SCB] OVERFLOW sample=%0d expected=%b actual=%b counter=%h",
                           total_samples, expected_overflow,
                           tr.overflow, tr.counter);
            end
        end
    endtask

    function void report();
        $display("\n========== VERIFICATION REPORT ==========");
        $display("Samples checked     : %0d", total_samples);
        $display("Reset samples       : %0d", reset_samples);
        $display("Hold samples        : %0d", hold_samples);
        $display("Expected wrap events: %0d", wrap_events);
        $display("Expected OVF highs  : %0d", overflow_assertions);
        $display("Counter errors      : %0d", counter_errors);
        $display("Overflow errors     : %0d", overflow_errors);
        if (total_samples > 0 && reset_samples > 0 &&
            hold_samples > 0 && wrap_events > 0 &&
            counter_errors == 0 && overflow_errors == 0)
            $display("RESULT: PASS (counter + combinational overflow)");
        else
            $display("RESULT: FAIL / INCOMPLETE");
        $display("=========================================\n");
    endfunction
endclass
