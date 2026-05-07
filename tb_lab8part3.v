`timescale 1ns / 1ps

module tb_lab8part3;

reg clk = 0;
always #5 clk = ~clk;

reg BTNL = 0, BTNR = 0, BTNC = 0;

wire [9:0] car_x;
wire [9:0] car_y;
wire [9:0] rival_x;
wire [9:0] rival_y;
wire [2:0] state_out;
wire collision_detected;
wire [7:0] random_val;

lfsr_8 prng (
    .clk(clk),
    .rst(BTNC),
    .random_val(random_val)
);

car_control_fsm #(
    .SLOW_LIMIT(10),
    .DEBOUNCE_LIMIT(5),
    .RIVAL_FRAME_LIMIT(4)
) fsm_uut (
    .clk(clk),
    .BTNL(BTNL),
    .BTNR(BTNR),
    .BTNC(BTNC),
    .car_x(car_x),
    .car_y(car_y),
    .rival_x(rival_x),
    .rival_y(rival_y),
    .state_out(state_out),
    .collision_detected(collision_detected)
);

initial begin

    BTNC = 1; #100;
    BTNC = 0; #100;

    BTNR = 1;
    #1000;
    BTNR = 0;
    #200;

    #2000;

    BTNL = 1;
    #1000;
    BTNL = 0;
    #200;

    BTNR = 1;
    #2000;
    BTNR = 0;
    #1000;

    BTNC = 1; #100;
    BTNC = 0; #100;

    #500;
    BTNL = 1; 
    #1000;
    BTNL = 0;
    #10000;
    $finish;
end

endmodule
