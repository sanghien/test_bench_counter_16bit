`timescale 1ns/1ps

class counter_environment;
    virtual counter_if vif;
    mailbox #(counter_transaction) gen2drv;
    mailbox #(counter_transaction) mnt2sb;
    counter_generator gen;
    counter_driver drv;
    counter_monitor mon;
    counter_scoreboard sb;

    function new(virtual counter_if vif);
        this.vif = vif;
        gen2drv = new();
        mnt2sb = new();
        gen = new(gen2drv);
        drv = new(vif, gen2drv);
        mon = new(vif, mnt2sb);
        sb = new(mnt2sb);
    endfunction

    task run();
        fork
            gen.run();
            drv.run();
            mon.run();
            sb.run();
        join_none

        // Driver has completed ALL transactions, not just received them.
        wait (drv.done);
        // The last rising-edge sample needs #1ps and mailbox processing.
        @(negedge vif.clk);
        if (mnt2sb.num() != 0)
            $fatal(1, "ENV: Scoreboard still has %0d unprocessed samples",
                   mnt2sb.num());
        $display("[ENV] Completed transactions: %0d",
                 drv.completed_transactions);
        sb.report();
    endtask
endclass
