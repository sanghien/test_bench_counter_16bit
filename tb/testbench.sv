`timescale 1ns/1ps

module tb;

    counter_16_bit dut (
        .clk(intf.clk),
        .rst_n(intf.rst_n),
        .enable(intf.enable),
        .counter(intf.counter),
        .overflow(intf.overflow)
    );

    counter_if intf();
    mailbox #(counter_transaction) gen2drv;
    mailbox #(counter_transaction) mnt2sb;

    initial begin
        intf.clk = 0;
        forever #5 intf.clk = ~intf.clk;
    end

    initial begin

        intf.rst_n = 0;
        intf.enable = 0;
        counter_driver drv;
        counter_monitor mon;
        counter_scoreboard sb;
        counter_generator gen;

        
        gen2drv = new();
        mnt2sb = new();

        gen = new(gen2drv);
        drv = new(intf, gen2drv);
        mon = new(intf, mnt2sb);
        sb  = new(mnt2sb);

        fork
        gen.run();
        drv.run();
        mon.run();
        sb.run();
        join_none

        
        #150ns;
        $display("rst_n: %b, enable: %b, counter: %h, overflow: %b", intf.rst_n, intf.enable, intf.counter, intf.overflow);
        $finish;

    end























endmodule