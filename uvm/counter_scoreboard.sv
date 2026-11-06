class counter_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(counter_scoreboard)

    // Receive transactions from Monitor
    uvm_analysis_imp #(counter_item, counter_scoreboard) imp;

    // Reference model
    logic [15:0] expected_counter;
    logic        expected_overflow;

    // Statistics
    int unsigned num_checks;
    int unsigned num_errors;

    // Only start checking after reset has been observed
    bit model_valid;


    function new(string name, uvm_component parent);
        super.new(name, parent);

        imp = new("imp", this);

        expected_counter  = 16'h0000;
        expected_overflow = 1'b0;

        num_checks = 0;
        num_errors = 0;

        model_valid = 0;
    endfunction


    function void write(counter_item tr);

        bit counter_ok;
        bit overflow_ok;


        // -----------------------------------------
        // Wait until the first reset is observed
        // -----------------------------------------
        if (!model_valid) begin

            if (tr.rst_n !== 1'b0)
                return;

            expected_counter = 16'h0000;
            model_valid      = 1;

        end

        // -----------------------------------------
        // Reference model for counter
        // -----------------------------------------
        if (tr.rst_n === 1'b0) begin

            expected_counter = 16'h0000;

        end
        else if (tr.rst_n === 1'b1) begin

            if (tr.enable === 1'b1)
                expected_counter = expected_counter + 16'd1;

        end


        // -----------------------------------------
        // Reference model for overflow
        // -----------------------------------------
        expected_overflow =
            (tr.enable === 1'b1) &&
            (expected_counter == 16'hFFFF);


        // -----------------------------------------
        // Compare counter
        // -----------------------------------------
        counter_ok = (tr.counter === expected_counter);

        if (!counter_ok) begin

            num_errors++;

            `uvm_error(
                "COUNTER_MISMATCH",
                $sformatf(
                    "rst_n=%0b enable=%0b Expected counter=%04h Actual counter=%04h",
                    tr.rst_n,
                    tr.enable,
                    expected_counter,
                    tr.counter
                )
            )

        end


        // -----------------------------------------
        // Compare overflow
        // -----------------------------------------
        overflow_ok = (tr.overflow === expected_overflow);

        if (!overflow_ok) begin

            num_errors++;

            `uvm_error(
                "OVERFLOW_MISMATCH",
                $sformatf(
                    "enable=%0b counter=%04h Expected overflow=%0b Actual overflow=%0b",
                    tr.enable,
                    tr.counter,
                    expected_overflow,
                    tr.overflow
                )
            )

        end


        num_checks++;


        // Do not spam the normal simulation log.
        // Only shown at higher verbosity.
        if (counter_ok && overflow_ok) begin

            `uvm_info(
                "SCB_PASS",
                $sformatf(
                    "PASS: rst_n=%0b enable=%0b counter=%04h overflow=%0b",
                    tr.rst_n,
                    tr.enable,
                    tr.counter,
                    tr.overflow
                ),
                UVM_HIGH
            )

        end

    endfunction


    function void report_phase(uvm_phase phase);
        super.report_phase(phase);

        `uvm_info(
            "SCB_SUMMARY",
            $sformatf(
                "Scoreboard completed: Checks=%0d Errors=%0d",
                num_checks,
                num_errors
            ),
            UVM_LOW
        )

    endfunction

endclass