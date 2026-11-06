module counter_16_bit (
    input logic clk,
    input logic rst_n,
    input logic enable,
    output logic [15:0] counter,
    output logic overflow
);

    always_comb begin
        overflow = enable && (counter == 16'hFFFF);
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            counter <= 16'h0000;
        end else if (enable) begin
            counter <= counter + 16'd1;
        end
    end

endmodule