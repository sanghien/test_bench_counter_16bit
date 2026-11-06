class counter_driver extends uvm_driver #(counter_item);

    `uvm_component_utils(counter_driver)

    virtual counter_if vif;


    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction


    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db#(virtual counter_if)::get(
                this, "", "vif", vif)) begin
            `uvm_fatal("NOVIF", "Cannot get virtual interface")
        end
    endfunction


    task run_phase(uvm_phase phase);

        counter_item req;

        forever begin

            // Get transaction from sequencer
            seq_item_port.get_next_item(req);

            // Wait for driver clocking block event (negedge clk)
            @(vif.drv_cb);

            // Drive DUT inputs
            vif.drv_cb.rst_n  <= req.rst_n;
            vif.drv_cb.enable <= req.enable;

            // Allow DUT to sample inputs at next posedge
            @(posedge vif.clk);

            // Tell sequencer this item has been processed
            seq_item_port.item_done();

        end

    endtask

endclass    