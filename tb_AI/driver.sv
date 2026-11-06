`timescale 1ns/1ps

class counter_driver;
    virtual counter_if vif;
    mailbox #(counter_transaction) gen2drv;
    bit done = 0;
    int unsigned completed_transactions = 0;

    function new(virtual counter_if vif,
                 mailbox #(counter_transaction) gen2drv);
        this.vif = vif;
        this.gen2drv = gen2drv;
    endfunction

    task run();
        counter_transaction tr;
        done = 0;
        forever begin
            gen2drv.get(tr);
            if (tr == null) begin
                done = 1;
                break;
            end

            // Set inputs away from DUT's active rising edge.
            @(negedge vif.clk);
            vif.rst_n = tr.rst_n;
            vif.enable = tr.enable;
            $display("[DRV] %-22s rst_n=%b enable=%b cycles=%0d",
                     tr.name, tr.rst_n, tr.enable, tr.cycles);

            // Keep these inputs for exactly tr.cycles rising edges.
            repeat (tr.cycles) @(posedge vif.clk);
            completed_transactions++;
        end
    endtask
endclass
