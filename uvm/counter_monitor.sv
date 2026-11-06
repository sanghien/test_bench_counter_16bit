class counter_monitor extends uvm_monitor;

    `uvm_component_utils(counter_monitor)

    virtual counter_if vif;

    uvm_analysis_port #(counter_item) ap;


    function new(string name, uvm_component parent);
        super.new(name, parent);

        ap = new("ap", this);
    endfunction


    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db#(virtual counter_if)::get(
                this, "", "vif", vif)) begin
            `uvm_fatal("NOVIF", "Cannot get virtual interface")
        end
    endfunction


    task run_phase(uvm_phase phase);

        counter_item tr;

        forever begin

            // Wait for monitor sampling event
            @(vif.mon_cb);

            // Create a new transaction for this sample
            tr = counter_item::type_id::create("tr");

            // Sample DUT inputs and outputs
            tr.rst_n    = vif.mon_cb.rst_n;
            tr.enable   = vif.mon_cb.enable;
            tr.counter  = vif.mon_cb.counter;
            tr.overflow = vif.mon_cb.overflow;

            // Broadcast transaction
            ap.write(tr);

        end

    endtask

endclass