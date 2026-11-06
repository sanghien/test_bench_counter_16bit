class counter_transaction;
    logic rst_n;
    logic enable;

function new(bit init_rst_n = 1, bit init_enable = 0);
        rst_n = init_rst_n;
        enable = init_enable;
    endfunction

function void display();
        $display("rst_n: %b, enable: %b", rst_n, enable);
    endfunction
endclass

module tb;
    counter_transaction tr_send;
    counter_transaction tr_recv;

    mailbox #(counter_transaction) gen2drv;

initial begin
    gen2drv = new();
    tr_send = new(0,1);
    tr_recv = new();
    tr_send.display();
    gen2drv.put(tr_send);
    gen2drv.get(tr_recv);
    tr_recv.display();
    $finish;
end
endmodule