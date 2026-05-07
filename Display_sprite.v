`timescale 1ns / 1ps

module Display_sprite #(
    parameter pixel_counter_width = 10,
    parameter OFFSET_BG_X = 200,
    parameter OFFSET_BG_Y = 150
)
(
    input clk,
    input BTNL,
    input BTNR,
    input BTNC,
    output HS, VS,
    output [11:0] vgaRGB
);

localparam bg1_width = 160;
localparam bg1_height = 240;
localparam main_car_width = 14;
localparam main_car_height = 16;
localparam rival_car_width = 14;
localparam rival_car_height = 16;
localparam PINK = 12'b101000001010;

wire pixel_clock;
wire [3:0] vgaRed, vgaGreen, vgaBlue;
wire [pixel_counter_width-1:0] hor_pix, ver_pix;
reg [11:0] output_color;
reg [11:0] next_color;
reg [15:0] bg_rom_addr;
wire [11:0] bg_color;
reg [7:0] car_rom_addr;
wire [11:0] car_color;
reg [7:0] rival_rom_addr;
wire [11:0] rival_color;
reg bg_on, car_on, rival_on;
wire [pixel_counter_width-1:0] car_x;
wire [pixel_counter_width-1:0] rival_x;
wire [pixel_counter_width-1:0] rival_y;
wire [2:0] fsm_state;
wire collision_detected;
wire [7:0] scroll_offset;
wire [19:0] bg_scroll_addr;

localparam car_y = 300;

car_control_fsm #(
    .OFFSET_BG_X(OFFSET_BG_X),
    .main_car_width(main_car_width),
    .rival_car_width(rival_car_width),
    .LEFT_BOUNDARY(244),
    .RIGHT_BOUNDARY(318)
) car_fsm (
    .clk(clk),
    .BTNL(BTNL),
    .BTNR(BTNR),
    .BTNC(BTNC),
    .car_x(car_x),
    .rival_x(rival_x),
    .rival_y(rival_y),
    .state_out(fsm_state),
    .collision_detected(collision_detected)
);

bg_scroll_counter #(
    .bg_height(bg1_height),
    .SCROLL_LIMIT(1_000_000)
) bg_scroller (
    .clk(clk),
    .collision_detected(collision_detected),
    .reset(BTNC),
    .scroll_offset(scroll_offset)
);


VGA_driver #(
    .WIDTH(pixel_counter_width)
) display_driver (
    .clk(clk),
    .vgaRed(vgaRed),
    .vgaGreen(vgaGreen),
    .vgaBlue(vgaBlue),
    .HS(HS),
    .VS(VS),
    .vgaRGB(vgaRGB),
    .pixel_clock(pixel_clock),
    .hor_pix(hor_pix),
    .ver_pix(ver_pix)
);

bg_rom bg1_rom (
    .clka(clk),
    .addra(bg_rom_addr),
    .douta(bg_color)
);

main_car_rom car1_rom (
    .clka(clk),
    .addra(car_rom_addr),
    .douta(car_color)
);

rival_car_rom rival1_rom (
    .clka(clk),
    .addra(rival_rom_addr),
    .douta(rival_color)
);

//main car
always @(posedge clk) begin
    if (hor_pix >= car_x && hor_pix < (car_x + main_car_width) &&
        ver_pix >= car_y && ver_pix < (car_y + main_car_height)) begin
        car_rom_addr <= (hor_pix - car_x) + (ver_pix - car_y)*main_car_width;
        car_on <= 1;
    end else begin
        car_on <= 0;
    end
end

//rival car 
always @(posedge clk) begin
    if (hor_pix >= rival_x && hor_pix < (rival_x + rival_car_width) &&
        ver_pix >= rival_y && ver_pix < (rival_y + rival_car_height)) begin
        rival_rom_addr <= (hor_pix - rival_x) + (ver_pix - rival_y)*rival_car_width;
        rival_on <= 1;
    end else begin
        rival_on <= 0;
    end
end

assign bg_scroll_addr = (hor_pix - OFFSET_BG_X) + 
                        (((ver_pix - OFFSET_BG_Y + scroll_offset) % bg1_height) * bg1_width);

always @(posedge clk) begin
    if (hor_pix >= OFFSET_BG_X && hor_pix < OFFSET_BG_X + bg1_width &&
        ver_pix >= OFFSET_BG_Y && ver_pix < OFFSET_BG_Y + bg1_height) begin
        bg_rom_addr <= bg_scroll_addr;
        bg_on <= 1;
    end else
        bg_on <= 0;
end

//rival > main > background
always @(posedge clk) begin
    if (rival_on) begin
        if (rival_color == PINK)
            next_color <= bg_color;
        else
            next_color <= rival_color;
    end else if (car_on) begin
        if (car_color == PINK)
            next_color <= bg_color;
        else
            next_color <= car_color;
    end else if (bg_on) begin
        next_color <= bg_color;
    end else
        next_color <= 0;
end

always @(posedge pixel_clock)
    output_color <= next_color;

assign vgaRed   = output_color[11:8];
assign vgaGreen = output_color[7:4];
assign vgaBlue  = output_color[3:0];

endmodule
