class counter_item extends uvm_sequence_item;

    // Stimulus
    rand logic rst_n;
    rand logic enable;

    // DUT observed outputs
    logic [15:0] counter;
    logic        overflow;

    `uvm_object_utils(counter_item)

    function new(string name = "counter_item");
        super.new(name);
    endfunction

endclass