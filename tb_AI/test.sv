`timescale 1ns/1ps

class counter_test;
    counter_environment env;

    function new(virtual counter_if vif);
        env = new(vif);
    endfunction

    task run();
        env.run();
    endtask
endclass
