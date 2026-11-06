`timescale 1ns/1ps


class counter_generator;
    mailbox #(counter_transaction) gen2drv;

    function new(mailbox #(counter_transaction) gen2drv);
        this.gen2drv = gen2drv;
    endfunction

    task run();
        counter_transaction tr_reset;
        counter_transaction tr_count;
        counter_transaction tr_hold;

        tr_reset = new(0,0);
        tr_count = new(1,1);
        tr_hold = new(1,0);

        gen2drv.put(tr_reset);
        gen2drv.put(tr_count);
        #100ns;
        $display("GEN: gui HOLD tai %0t", $time);
        gen2drv.put(tr_hold);

    endtask




endclass