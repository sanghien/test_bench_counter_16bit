`timescale 1ns/1ps

module tb;
    counter_if intf();
    counter_test test;

    // THIS IS YOUR REAL DUT: add its RTL source when compiling.
    // If the module / port names differ, adapt ONLY this instance.
    counter_16_bit dut (
        .clk      (intf.clk),
        .rst_n    (intf.rst_n),
        .enable   (intf.enable),
        .counter  (intf.counter),
        .overflow (intf.overflow)
    );

    initial begin
        intf.clk = 1'b0;
        forever #5ns intf.clk = ~intf.clk; // 10 ns clock period
    end

    // Watchdog, NOT the normal end-of-test condition.
    initial begin
        #1ms;
        $fatal(1, "TIMEOUT: verification did not finish");
    end

    initial begin
        // DUT inputs must be known before first rising clock edge.
        intf.rst_n  = 1'b0;
        intf.enable = 1'b0;

        // The scoreboard implements the exact overflow rule of counter.sv.
        test = new(intf);
        test.run();
        $finish;
    end
endmodule
