class counter_base_sequence extends uvm_sequence #(counter_item);

    `uvm_object_utils(counter_base_sequence)

    function new(string name = "counter_base_sequence");
        super.new(name);
    endfunction


    task send_item(bit rst_n, bit enable);

        counter_item req;

        req = counter_item::type_id::create("req");

        start_item(req);

        req.rst_n  = rst_n;
        req.enable = enable;

        finish_item(req);

    endtask

endclass

class counter_reset_sequence extends counter_base_sequence;

    `uvm_object_utils(counter_reset_sequence)

    function new(string name = "counter_reset_sequence");
        super.new(name);
    endfunction


    task body();

        // Assert reset
        send_item(0, 0);

        // Release reset, keep counter disabled
        send_item(1, 0);

    endtask

endclass

class counter_count_sequence extends counter_base_sequence;

    `uvm_object_utils(counter_count_sequence)

    int unsigned num_cycles = 10;

    function new(string name = "counter_count_sequence");
        super.new(name);
    endfunction


    task body();

        repeat (num_cycles) begin
            send_item(1, 1);
        end

    endtask

endclass

class counter_hold_sequence extends counter_base_sequence;

    `uvm_object_utils(counter_hold_sequence)

    int unsigned num_cycles = 5;

    function new(string name = "counter_hold_sequence");
        super.new(name);
    endfunction


    task body();

        repeat (num_cycles) begin
            send_item(1, 0);
        end

    endtask

endclass

class counter_toggle_sequence extends counter_base_sequence;

    `uvm_object_utils(counter_toggle_sequence)

    int unsigned count_cycles_before = 3;
    int unsigned hold_cycles         = 3;
    int unsigned count_cycles_after  = 3;

    function new(string name = "counter_toggle_sequence");
        super.new(name);
    endfunction


    task body();

        // Count
        repeat (count_cycles_before) begin
            send_item(1, 1);
        end

        // Hold
        repeat (hold_cycles) begin
            send_item(1, 0);
        end

        // Count again
        repeat (count_cycles_after) begin
            send_item(1, 1);
        end

    endtask

endclass

class counter_reset_mid_sequence extends counter_base_sequence;

    `uvm_object_utils(counter_reset_mid_sequence)

    int unsigned count_cycles = 5;

    function new(string name = "counter_reset_mid_sequence");
        super.new(name);
    endfunction


    task body();

        // Let counter run first
        repeat (count_cycles) begin
            send_item(1, 1);
        end

        // Assert reset while counter is running
        send_item(0, 0);

        // Release reset, keep counter disabled
        send_item(1, 0);

    endtask

endclass

class counter_boundary_sequence extends counter_base_sequence;

    `uvm_object_utils(counter_boundary_sequence)

    function new(string name = "counter_boundary_sequence");
        super.new(name);
    endfunction


    task body();

        // Start from reset
        send_item(0, 0);

        // Release reset
        send_item(1, 0);

        // Count from 16'h0000 to 16'hFFFE
        repeat (16'hFFFE) begin
            send_item(1, 1);
        end

        // One more cycle: FFFE -> FFFF
        send_item(1, 1);

    endtask

endclass

class counter_overflow_sequence extends counter_base_sequence;

    `uvm_object_utils(counter_overflow_sequence)

    function new(string name = "counter_overflow_sequence");
        super.new(name);
    endfunction


    task body();

        // Reset to known state
        send_item(0, 0);

        // Release reset
        send_item(1, 0);

        // Count up to 16'hFFFE
        repeat (16'hFFFE) begin
            send_item(1, 1);
        end

        // FFFE -> FFFF
        send_item(1, 1);

        // FFFF -> 0000
        // Overflow should be observed around this boundary
        send_item(1, 1);

    endtask

endclass

class counter_random_sequence extends counter_base_sequence;

    `uvm_object_utils(counter_random_sequence)

    int unsigned num_items = 100;

    function new(string name = "counter_random_sequence");
        super.new(name);
    endfunction


    task body();

        counter_item req;

        repeat (num_items) begin

            req = counter_item::type_id::create("req");

            start_item(req);

            assert(req.randomize())
            else
                `uvm_error(
                    "RAND_FAIL",
                    "Failed to randomize counter_item"
                )

            finish_item(req);

        end

    endtask

endclass