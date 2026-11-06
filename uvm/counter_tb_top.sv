`timescale 1ns/1ps

module tb_top;

    import uvm_pkg::*;
    import counter_pkg::*;


    // =========================================================
    // Clock
    // =========================================================
    logic clk;

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end


    // =========================================================
    // Interface
    // =========================================================
    counter_if intf (
        .clk(clk)
    );


    // =========================================================
    // DUT
    // =========================================================
    counter_16_bit dut (
        .clk      (clk),
        .rst_n    (intf.rst_n),
        .enable   (intf.enable),
        .counter  (intf.counter),
        .overflow (intf.overflow)
    );


    // =========================================================
    // Start UVM
    // =========================================================
    initial begin

        // Pass the interface handle to UVM components
        uvm_config_db#(virtual counter_if)::set(
            null,
            "uvm_test_top.env.agent.*",
            "vif",
            intf
        );

        // Test is selected by +UVM_TESTNAME=<test_name>
        run_test();

    end

endmodule