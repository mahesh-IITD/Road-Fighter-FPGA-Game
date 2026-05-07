`timescale 1ns / 1ps

module car_control_fsm #(
    parameter OFFSET_BG_X    = 200,
    parameter main_car_width = 14,
    parameter rival_car_width = 14,
    parameter LEFT_BOUNDARY  = 244,
    parameter RIGHT_BOUNDARY = 318,
    parameter SLOW_LIMIT     = 1_500_000,
    parameter DEBOUNCE_LIMIT = 100_000,
    parameter RIVAL_FRAME_LIMIT = 1_000_000
)
(
    input clk,
    input BTNL,
    input BTNR,
    input BTNC,
    output reg [9:0] car_x,
    output wire [9:0] car_y,
    output reg [9:0] rival_x,
    output reg [9:0] rival_y,
    output reg [2:0] state_out,
    output reg collision_detected,
    output reg [7:0] random_seed_trigger  
);

localparam START     = 3'b000;
localparam IDLE      = 3'b001;
localparam LEFT_CAR  = 3'b010;
localparam RIGHT_CAR = 3'b011;
localparam COLLIDE   = 3'b100;

reg [2:0] current_state, next_state;

localparam STEP_SIZE      = 1;
localparam INITIAL_CAR_X  = 270;
localparam INITIAL_RIVAL_Y = 150;  
localparam RIVAL_BOTTOM   = 374;  
localparam RIVAL_LEFT_MIN = 244;   
localparam RIVAL_RIGHT_MAX = 318;  

reg [21:0] slow_count = 0;
reg [21:0] rival_frame_count = 0;

reg [20:0] debounce_left_cnt = 0;
reg [20:0] debounce_right_cnt = 0;
reg [20:0] debounce_center_cnt = 0;

reg BTNL_stable = 0;
reg BTNR_stable = 0;
reg BTNC_stable = 0;

wire [7:0] random_x;
lfsr_8 lfsr_inst (
    .clk(clk),
    .rst(BTNC_stable),
    .random_val(random_x)
);

assign car_y = 300;

always @(posedge clk) begin
    if (BTNL != BTNL_stable) begin
        if (debounce_left_cnt < DEBOUNCE_LIMIT)
            debounce_left_cnt <= debounce_left_cnt + 1;
        else begin
            BTNL_stable <= BTNL;
            debounce_left_cnt <= 0;
        end
    end else
        debounce_left_cnt <= 0;
    
    if (BTNR != BTNR_stable) begin
        if (debounce_right_cnt < DEBOUNCE_LIMIT)
            debounce_right_cnt <= debounce_right_cnt + 1;
        else begin
            BTNR_stable <= BTNR;
            debounce_right_cnt <= 0;
        end
    end else
        debounce_right_cnt <= 0;
    
    if (BTNC != BTNC_stable) begin
        if (debounce_center_cnt < DEBOUNCE_LIMIT)
            debounce_center_cnt <= debounce_center_cnt + 1;
        else begin
            BTNC_stable <= BTNC;
            debounce_center_cnt <= 0;
        end
    end else
        debounce_center_cnt <= 0;
end

wire collision_left  = (car_x < LEFT_BOUNDARY);
wire collision_right = (car_x + main_car_width > RIGHT_BOUNDARY);

wire rival_collision = (car_x < rival_x + rival_car_width) && 
                       (car_x + main_car_width > rival_x) &&
                       (300 < rival_y + 16) && 
                       (300 + 16 > rival_y);

always @(posedge clk) begin
    if (BTNC_stable) begin
        current_state <= START;
        car_x <= INITIAL_CAR_X;
        rival_x <= RIVAL_LEFT_MIN + (random_x % (RIVAL_RIGHT_MAX - RIVAL_LEFT_MIN - rival_car_width));
        rival_y <= INITIAL_RIVAL_Y;
        state_out <= START;
        slow_count <= 0;
        rival_frame_count <= 0;
        collision_detected <= 0;
        random_seed_trigger <= 0;
    end else begin
        current_state <= next_state;
        state_out <= next_state;
        
        if ((next_state == LEFT_CAR || next_state == RIGHT_CAR) && !(collision_left || collision_right)) begin
            if (slow_count < SLOW_LIMIT) begin
                slow_count <= slow_count + 1;
            end else begin
                slow_count <= 0;
                if (next_state == LEFT_CAR && !collision_left)
                    car_x <= car_x - STEP_SIZE;
                else if (next_state == RIGHT_CAR && !collision_right)
                    car_x <= car_x + STEP_SIZE;
            end
        end else begin
            slow_count <= 0;
        end
        
        if (next_state != COLLIDE) begin
            if (rival_frame_count < RIVAL_FRAME_LIMIT) begin
                rival_frame_count <= rival_frame_count + 1;
            end else begin
                rival_frame_count <= 0;
                if (rival_y == RIVAL_BOTTOM) begin

                    rival_y <= INITIAL_RIVAL_Y;
                    rival_x <= RIVAL_LEFT_MIN + (random_x % (RIVAL_RIGHT_MAX - RIVAL_LEFT_MIN - rival_car_width));
                    random_seed_trigger <= ~random_seed_trigger;  
                end else begin
                    rival_y <= rival_y + 1;  
                end
            end
        end
        
        collision_detected <= (next_state == COLLIDE);
    end
end

always @(*) begin
    next_state = current_state;
    case (current_state)
        START: begin
            if (BTNL_stable)
                next_state = LEFT_CAR;
            else if (BTNR_stable)
                next_state = RIGHT_CAR;
            else
                next_state = IDLE;
        end
        IDLE: begin
            if (BTNL_stable)
                next_state = LEFT_CAR;
            else if (BTNR_stable)
                next_state = RIGHT_CAR;
            else if (collision_left || collision_right || rival_collision)
                next_state = COLLIDE;
            else
                next_state = IDLE;
        end
        LEFT_CAR: begin
            if (collision_left || rival_collision)
                next_state = COLLIDE;
            else if (!BTNL_stable)
                next_state = IDLE;
            else
                next_state = LEFT_CAR;
        end
        RIGHT_CAR: begin
            if (collision_right || rival_collision)
                next_state = COLLIDE;
            else if (!BTNR_stable)
                next_state = IDLE;
            else
                next_state = RIGHT_CAR;
        end
        COLLIDE: next_state = COLLIDE;
        default: next_state = START;
    endcase
end

endmodule
