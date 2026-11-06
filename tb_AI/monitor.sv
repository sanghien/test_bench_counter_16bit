`timescale 1ns/1ps

class counter_monitor;
    virtual counter_if vif;
    mailbox #(counter_transaction) mnt2sb;
    bit verbose = 0;

    function new(virtual counter_if vif,
                 mailbox #(counter_transaction) mnt2sb);
        this.vif = vif;
        this.mnt2sb = mnt2sb;
    endfunction

    task run();
        counter_transaction sample;
        forever begin
            @(posedge vif.clk);
            // Observe outputs after DUT nonblocking assignments update.
            #1ps;
            sample = new();   // NEVER reuse one object in a mailbox.
            sample.rst_n   = vif.rst_n;
            sample.enable  = vif.enable;
            sample.counter = vif.counter;
            sample.overflow = vif.overflow;
            mnt2sb.put(sample);
            if (verbose)
                $display("[MON] rst_n=%b enable=%b counter=%h overflow=%b",
                         sample.rst_n, sample.enable,
                         sample.counter, sample.overflow);
        end
    endtask
endclass
