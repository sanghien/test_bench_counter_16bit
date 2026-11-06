class counter_base_test extends uvm_test;

    `uvm_component_utils(counter_base_test)

    counter_env env;


    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction


    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        env = counter_env::type_id::create("env", this);
    endfunction

endclass

class counter_basic_test extends counter_base_test;

    `uvm_component_utils(counter_basic_test)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction


    task run_phase(uvm_phase phase);

        counter_reset_sequence      reset_seq;
        counter_count_sequence      count_seq;
        counter_hold_sequence       hold_seq;
        counter_toggle_sequence     toggle_seq;
        counter_reset_mid_sequence  reset_mid_seq;


        phase.raise_objection(this);


        // =========================================================
        // VP01 - Reset
        // =========================================================
        reset_seq = counter_reset_sequence::type_id::create(
                        "reset_seq_vp01"
                    );

        reset_seq.start(env.agent.seqr);


        // =========================================================
        // VP02 - Normal Count
        // =========================================================
        reset_seq = counter_reset_sequence::type_id::create(
                        "reset_seq_vp02"
                    );

        reset_seq.start(env.agent.seqr);


        count_seq = counter_count_sequence::type_id::create(
                        "count_seq"
                    );

        count_seq.num_cycles = 10;

        count_seq.start(env.agent.seqr);


        // =========================================================
        // VP03 - Hold
        //
        // Count first so that counter has a non-zero value,
        // then disable counting and check that value is held.
        // =========================================================
        reset_seq = counter_reset_sequence::type_id::create(
                        "reset_seq_vp03"
                    );

        reset_seq.start(env.agent.seqr);


        count_seq = counter_count_sequence::type_id::create(
                        "count_seq_before_hold"
                    );

        count_seq.num_cycles = 5;

        count_seq.start(env.agent.seqr);


        hold_seq = counter_hold_sequence::type_id::create(
                        "hold_seq"
                    );

        hold_seq.num_cycles = 5;

        hold_seq.start(env.agent.seqr);


        // =========================================================
        // VP04 - Enable Transition: 1 -> 0 -> 1
        // =========================================================
        reset_seq = counter_reset_sequence::type_id::create(
                        "reset_seq_vp04"
                    );

        reset_seq.start(env.agent.seqr);


        toggle_seq = counter_toggle_sequence::type_id::create(
                        "toggle_seq"
                    );

        toggle_seq.start(env.agent.seqr);


        // =========================================================
        // VP05 - Reset During Count
        // =========================================================
        reset_seq = counter_reset_sequence::type_id::create(
                        "reset_seq_vp05"
                    );

        reset_seq.start(env.agent.seqr);


        reset_mid_seq = counter_reset_mid_sequence::type_id::create(
                            "reset_mid_seq"
                        );

        reset_mid_seq.count_cycles = 5;

        reset_mid_seq.start(env.agent.seqr);


        phase.drop_objection(this);

    endtask

endclass

class counter_boundary_test extends counter_base_test;

    `uvm_component_utils(counter_boundary_test)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction


    task run_phase(uvm_phase phase);

        counter_boundary_sequence boundary_seq;
        counter_overflow_sequence overflow_seq;


        phase.raise_objection(this);


        // =========================================================
        // VP06 - Boundary Value
        // Check counter near maximum value:
        // FFFE -> FFFF
        // =========================================================
        boundary_seq =
            counter_boundary_sequence::type_id::create(
                "boundary_seq"
            );

        boundary_seq.start(env.agent.seqr);


        // =========================================================
        // VP07 - Wrap-around
        // VP08 - Overflow Signal
        //
        // Check:
        // FFFE -> FFFF -> 0000
        // and overflow behavior around FFFF
        // =========================================================
        overflow_seq =
            counter_overflow_sequence::type_id::create(
                "overflow_seq"
            );

        overflow_seq.start(env.agent.seqr);


        phase.drop_objection(this);

    endtask

endclass

class counter_random_test extends counter_base_test;

    `uvm_component_utils(counter_random_test)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction


    task run_phase(uvm_phase phase);

        counter_reset_sequence  reset_seq;
        counter_random_sequence random_seq;


        phase.raise_objection(this);


        // Reset DUT to a known state before random testing
        reset_seq =
            counter_reset_sequence::type_id::create(
                "reset_seq"
            );

        reset_seq.start(env.agent.seqr);


        // =========================================================
        // VP09 - Random Operations
        // Randomize rst_n and enable
        // =========================================================
        random_seq =
            counter_random_sequence::type_id::create(
                "random_seq"
            );

        random_seq.num_items = 100;

        random_seq.start(env.agent.seqr);


        phase.drop_objection(this);

    endtask

endclass