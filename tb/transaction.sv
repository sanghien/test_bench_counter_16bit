class counter_transaction;
    logic rst_n;
    logic enable;
    logic [15:0] counter;
    logic overflow;

    function new(bit init_rst_n = 1, bit init_enable = 0);
        rst_n = init_rst_n;
        enable = init_enable;
    endfunction
endclass