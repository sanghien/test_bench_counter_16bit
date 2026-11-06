`timescale 1ns/1ps

// Real signals connecting the testbench and DUT.
interface counter_if;
    logic clk;
    logic rst_n;
    logic enable;
    logic [15:0] counter;
    logic overflow;
endinterface
