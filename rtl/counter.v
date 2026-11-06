module counter_16_bit (
    input wire clk,
    input wire rst_n,
    input wire enable,
    output reg [15:0] counter,
    output wire overflow
);

    assign overflow = enable && (counter == 16'hFFFF);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            counter <= 16'h0000;
        end else if (enable) begin
            counter <= counter + 16'd1;
        end
    end

endmodule