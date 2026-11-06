class counter_driver;
    virtual counter_if vif;
    mailbox #(counter_transaction) gen2drv;

    function new(virtual counter_if vif, mailbox #(counter_transaction) gen2drv);
        this.vif = vif;
        this.gen2drv = gen2drv;
    endfunction

    task run();
        counter_transaction tr;
        forever begin
        gen2drv.get(tr);
        @(negedge vif.clk);
        $display("DRV: time=%0t, rst_n=%b, enable=%b",$time, tr.rst_n, tr.enable);

        vif.rst_n = tr.rst_n;
        vif.enable = tr.enable;
        end
    endtask
endclass    