class counter_coverage extends uvm_subscriber #(counter_item);

    `uvm_component_utils(counter_coverage)

    counter_item tr;


    covergroup counter_cg;

        // Reset coverage
        cp_rst_n : coverpoint tr.rst_n {
            bins reset_assert  = {0};
            bins reset_release = {1};
        }

        // Enable coverage
        cp_enable : coverpoint tr.enable {
            bins disabled = {0};
            bins enabled = {1};
        }

        // Counter boundary coverage
        cp_counter : coverpoint tr.counter {
            bins zero     = {16'h0000};
            bins low      = {[16'h0001:16'hFFFD]};
            bins near_max = {16'hFFFE};
            bins max      = {16'hFFFF};
        }

        // Overflow coverage
        cp_overflow : coverpoint tr.overflow {
            bins no_overflow = {0};
            bins overflow    = {1};
        }

        // Cross coverage
        rst_enable_cross : cross cp_rst_n, cp_enable;

        enable_overflow_cross : cross cp_enable, cp_overflow;

    endgroup


    function new(string name, uvm_component parent);
        super.new(name, parent);

        counter_cg = new();
    endfunction


    function void write(counter_item t);

        tr = t;

        counter_cg.sample();

    endfunction


endclass