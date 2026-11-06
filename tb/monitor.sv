class counter_monitor;
    virtual counter_if intf;
    mailbox #(counter_transaction) mnt2sb;

    function new(virtual counter_if intf, mailbox #(counter_transaction) mnt2sb);
        this.intf = intf;
        this.mnt2sb = mnt2sb;
    endfunction

    task run();
        counter_transaction tr;
        forever begin
            @(posedge intf.clk);
            #1ps;
            tr = new();
            tr.rst_n = intf.rst_n;
            tr.enable = intf.enable;
            tr.counter = intf.counter;
            tr.overflow = intf.overflow;
            mnt2sb.put(tr);
            //$display("counter = %0d, overflow = %b", intf.counter, intf.overflow);
        end
    endtask
endclass