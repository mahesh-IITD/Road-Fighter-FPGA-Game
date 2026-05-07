`timescale 1ns / 1ps

module bg_scroll_counter #(
    parameter bg_height = 240,
    parameter SCROLL_LIMIT = 400_000  
)
(
    input clk,
    input collision_detected,  
    input reset,               
    output reg [7:0] scroll_offset
);

reg [19:0] scroll_counter = 0;

always @(posedge clk) begin
    if (reset) begin
        scroll_offset <= 0;
        scroll_counter <= 0;
    end else if (collision_detected) begin
        
        scroll_offset <= scroll_offset;
        scroll_counter <= 0;
    end else begin
        
        if (scroll_counter < SCROLL_LIMIT) begin
            scroll_counter <= scroll_counter + 1;
        end else begin
            scroll_counter <= 0;
            
            if (scroll_offset == 0)
                scroll_offset <= bg_height - 1;
            else
                scroll_offset <= scroll_offset - 1;
        end
    end
end

endmodule
