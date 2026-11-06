`timescale 1ns/1ps

class counter_transaction;
    logic clk;
    logic rst_n;
    logic enable;
    logic [15:0] counter;
    logic overflow;

    function new(bit rst_n_init, bit enable_init, logic [15:0] counter_init);
        clk = 0;
        rst_n = rst_n_init;
        enable = enable_init;
        counter = counter_init;
        overflow = 0;
    endfunction

    function void display();
        $display("clk: %b, rst_n: %b, enable: %b, counter: %h, overflow: %b", clk, rst_n, enable, counter, overflow);
    endfunction

    task increase_count ();
        #20;
        counter = counter + 16'd1;
        display();
    endtask
endclass

module tb;
    counter_transaction tr;

initial begin
    tr = new(0,1,16'h000A);
    tr.display();
    tr.increase_count();
    tr.increase_count();
    $finish;
end
endmodule