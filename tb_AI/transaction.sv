`timescale 1ns/1ps

// Requests from Generator to Driver; Monitor also uses a separate
// instance to hold one sampled set of DUT signals.
class counter_transaction;
    logic rst_n;
    logic enable;
    logic [15:0] counter;
    logic overflow;

    // The Driver holds rst_n/enable for this many rising clock edges.
    int unsigned cycles;
    string name;

    function new(
        bit init_rst_n = 1'b1,
        bit init_enable = 1'b0,
        int unsigned init_cycles = 1,
        string init_name = ""
    );
        rst_n   = init_rst_n;
        enable  = init_enable;
        cycles  = init_cycles;
        name    = init_name;
        counter = 'x;   // Not a value driven by the Generator.
        overflow = 1'bx;
    endfunction
endclass
