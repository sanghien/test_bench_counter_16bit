interface counter_if(input logic clk);

    // DUT input signals
    logic rst_n;
    logic enable;

    // DUT output signals
    logic [15:0] counter;
    logic        overflow;


    // Driver clocking block
    // Drive stimulus at negedge so inputs are stable
    // before DUT samples them at the next posedge.
    clocking drv_cb @(negedge clk);
        output rst_n;
        output enable;
    endclocking


    // Monitor clocking block
    // Sample DUT behavior at posedge.
    clocking mon_cb @(posedge clk);
        input #0 rst_n;
        input #0 enable;
        input #0 counter;
        input #0 overflow;
    endclocking

endinterface