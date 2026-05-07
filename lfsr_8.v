`timescale 1ns / 1ps

module lfsr_8 #(
    parameter SEED = 151
)
(
    input clk,
    input rst,
    output reg [7:0] random_val
);

always @(posedge clk) begin
    if (rst) begin
        random_val <= SEED[7:0];
    end else begin
        
        random_val <= {random_val[6:0], random_val[7] ^ random_val[5] ^ random_val[4] ^ random_val[3]};
    end
end

endmodule
