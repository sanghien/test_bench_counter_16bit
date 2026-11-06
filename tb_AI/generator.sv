`timescale 1ns/1ps

class counter_generator;
    mailbox #(counter_transaction) gen2drv;

    function new(mailbox #(counter_transaction) gen2drv);
        this.gen2drv = gen2drv;
    endfunction

    // Each call creates a NEW object (mailboxes transfer object handles).
    task send(bit rst_n, bit enable, int unsigned cycles, string name);
        counter_transaction tr;
        if (cycles == 0) $fatal(1, "GEN: cycles must be > 0");
        tr = new(rst_n, enable, cycles, name);
        gen2drv.put(tr);
        $display("[GEN] %-22s rst_n=%b enable=%b cycles=%0d",
                 name, rst_n, enable, cycles);
    endtask

    task run();
        // Reset -> count -> hold -> resume.
        send(0, 0, 2, "INITIAL_RESET");
        send(1, 1, 10, "COUNT_10");
        send(1, 0, 5, "HOLD_5");
        send(1, 1, 10, "RESUME_10");

        // Reset has priority even when enable is asserted.
        send(0, 1, 2, "RESET_WHILE_ENABLED");
        send(1, 0, 2, "HOLD_AFTER_RESET");

        // From 0, 65535 enabled edges reach FFFF; overflow must be 1.
        send(0, 0, 2, "RESET_FOR_OVERFLOW");
        send(1, 1, 65535, "REACH_FFFF");

        // counter remains FFFF, but overflow must fall to 0 when enable=0.
        send(1, 0, 4, "HOLD_AT_FFFF");

        // Re-enabling at FFFF wraps the counter to 0000 (overflow returns 0).
        send(1, 1, 2, "WRAP_AND_CONTINUE");
        send(1, 0, 4, "HOLD_AFTER_WRAP");

        // A short deterministic random test (seed from simulator).
        repeat (20) begin
            send(bit'($urandom_range(0, 1)),
                 bit'($urandom_range(0, 1)),
                 $urandom_range(1, 5),
                 "RANDOM");
        end

        // End-of-stream marker: Driver finishes only AFTER all requests.
        gen2drv.put(null);
    endtask
endclass
