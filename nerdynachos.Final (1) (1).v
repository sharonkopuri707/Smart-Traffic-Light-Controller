

//=================================================================
//
// DflipFlop

// Inputs
//   clk,   1-bit,      rising-edge clock
//   d,     WIDTH-bits, data input
//   a_rst, 1-bit,      async reset active high; drives q to 0
//   pre,   1-bit,      preset (not implemented)
//   en,    1-bit,      clock enable; 0=hold, 1=update
//
// Outputs
//   q,     WIDTH-bits, stored value
//   q_inv, WIDTH-bits, complement of q
//
//=================================================================
module DflipFlop(q, q_inv, clk, d, a_rst, pre, en);
parameter WIDTH = 1;

output [WIDTH-1:0] q;
output [WIDTH-1:0] q_inv;
input              clk;
input  [WIDTH-1:0] d;
input              a_rst;
input              pre;
input              en;

reg [WIDTH-1:0] q;
reg [WIDTH-1:0] q_inv;

//initialize to 0 at sim start so regs never propagate 
initial begin
    q     = {WIDTH{1'b0}};
    q_inv = {WIDTH{1'b1}};
end

always @(posedge clk or posedge a_rst)
begin
    if (a_rst == 1'b1) begin
        q     <= {WIDTH{1'b0}};
        q_inv <= {WIDTH{1'b1}};
    end else if (en == 1'b0) begin
        // hold when enable is low
    end else begin
        q     <= d;
        q_inv <= ~d;
    end
end

endmodule


//=================================================================
//
// Multiplexer2
//
// Inputs
//   in0, WIDTH-bits, data for sel=0
//   in1, WIDTH-bits, data for sel=1
//   sel, 1-bit,      select
//
// Output
//   out, WIDTH-bits, selected data
//
//=================================================================
module Multiplexer2(out, in0, in1, sel);
parameter WIDTH = 1;

output [WIDTH-1:0] out;
input  [WIDTH-1:0] in0;
input  [WIDTH-1:0] in1;
input              sel;

wire sel_0, sel_1;
assign sel_0 = ~sel;
assign sel_1 =  sel;

assign out = ({WIDTH{sel_0}} & in0) |
             ({WIDTH{sel_1}} & in1) ;

endmodule

//=================================================================
//
// Multiplexer4
//
// Inputs
//   in0-in3, WIDTH-bits each
//   sel,     2-bits
//
// Output
//   out, WIDTH-bits
//
//=================================================================
module Multiplexer4(out, in0, in1, in2, in3, sel);
parameter WIDTH = 1;

output [WIDTH-1:0] out;
input  [WIDTH-1:0] in0;
input  [WIDTH-1:0] in1;
input  [WIDTH-1:0] in2;
input  [WIDTH-1:0] in3;
input  [1:0]       sel;

wire sel_0, sel_1, sel_2, sel_3;
assign sel_0 = ~sel[1] & ~sel[0];
assign sel_1 = ~sel[1] &  sel[0];
assign sel_2 =  sel[1] & ~sel[0];
assign sel_3 =  sel[1] &  sel[0];

assign out = ({WIDTH{sel_0}} & in0) |
             ({WIDTH{sel_1}} & in1) |
             ({WIDTH{sel_2}} & in2) |
             ({WIDTH{sel_3}} & in3) ;

endmodule


//=================================================================
//
// Multiplexer8
//
// Inputs
//   in0-in7, WIDTH-bits each
//   sel,     3-bits
//
// Output
//   out, WIDTH-bits
//
//=================================================================
module Multiplexer8(out, in0, in1, in2, in3, in4, in5, in6, in7, sel);
parameter WIDTH = 1;

output [WIDTH-1:0] out;
input  [WIDTH-1:0] in0;
input  [WIDTH-1:0] in1;
input  [WIDTH-1:0] in2;
input  [WIDTH-1:0] in3;
input  [WIDTH-1:0] in4;
input  [WIDTH-1:0] in5;
input  [WIDTH-1:0] in6;
input  [WIDTH-1:0] in7;
input  [2:0]       sel;

wire sel_0, sel_1, sel_2, sel_3, sel_4, sel_5, sel_6, sel_7;
assign sel_0 = ~sel[2] & ~sel[1] & ~sel[0];
assign sel_1 = ~sel[2] & ~sel[1] &  sel[0];
assign sel_2 = ~sel[2] &  sel[1] & ~sel[0];
assign sel_3 = ~sel[2] &  sel[1] &  sel[0];
assign sel_4 =  sel[2] & ~sel[1] & ~sel[0];
assign sel_5 =  sel[2] & ~sel[1] &  sel[0];
assign sel_6 =  sel[2] &  sel[1] & ~sel[0];
assign sel_7 =  sel[2] &  sel[1] &  sel[0];

assign out = ({WIDTH{sel_0}} & in0) |
             ({WIDTH{sel_1}} & in1) |
             ({WIDTH{sel_2}} & in2) |
             ({WIDTH{sel_3}} & in3) |
             ({WIDTH{sel_4}} & in4) |
             ({WIDTH{sel_5}} & in5) |
             ({WIDTH{sel_6}} & in6) |
             ({WIDTH{sel_7}} & in7) ;

endmodule


//=================================================================
//
// TwoCounter
//
// 2-bit ripple binary counter, Counts 0-3, wraps on Reset
//
// Inputs
//   Clock, 1-bit, rising-edge clock
//   Reset, 1-bit, async reset
//
// Outputs
//   q0, 1-bit, bit 0 (LSB)
//   q1, 1-bit, bit 1
//
//=================================================================
module TwoCounter(q0, q1, Clock, Reset);

output q0;
output q1;
input  Clock;
input  Reset;

wire q0_Q, q0_Qn, q1_Q, xor0;

DflipFlop reg0 (q0_Q, q0_Qn, Clock, q0_Qn, Reset, 1'b0, 1'b1);
assign xor0 = q0_Q ^ q1_Q;
DflipFlop reg1 (q1_Q,      , Clock, xor0,   Reset, 1'b0, 1'b1);

assign q0 = q0_Q;
assign q1 = q1_Q;

endmodule


//=================================================================
//
// SixCounter
//
// 6-bit ripple binary counter, Used as second-level timer base.
// Resets when Reset goes high so each phase starts from 0.
//
// Inputs
//   Clock, 1-bit, 1 Hz clock
//   Reset, 1-bit, async reset
//
// Outputs
//   q0-q5, 1-bit each (q0 = LSB)
//
//=================================================================
module SixCounter(q0, q1, q2, q3, q4, q5, Clock, Reset);

output q0, q1, q2, q3, q4, q5;
input  Clock;
input  Reset;

wire q0_Q, q0_Qn, q1_Q, q2_Q, q3_Q, q4_Q, q5_Q;
wire and01, and012, and0123, and01234;
wire xor1, xor2, xor3, xor4, xor5;

DflipFlop r0 (q0_Q, q0_Qn, Clock, q0_Qn,    Reset, 1'b0, 1'b1);

assign and01    = q0_Q    & q1_Q;
assign xor1     = q0_Q    ^ q1_Q;
DflipFlop r1 (q1_Q, , Clock, xor1,    Reset, 1'b0, 1'b1);

assign and012   = and01   & q2_Q;
assign xor2     = and01   ^ q2_Q;
DflipFlop r2 (q2_Q, , Clock, xor2,    Reset, 1'b0, 1'b1);

assign and0123  = and012  & q3_Q;
assign xor3     = and012  ^ q3_Q;
DflipFlop r3 (q3_Q, , Clock, xor3,    Reset, 1'b0, 1'b1);

assign and01234 = and0123 & q4_Q;
assign xor4     = and0123 ^ q4_Q;
DflipFlop r4 (q4_Q, , Clock, xor4,    Reset, 1'b0, 1'b1);

assign xor5     = and01234 ^ q5_Q;
DflipFlop r5 (q5_Q, , Clock, xor5,    Reset, 1'b0, 1'b1);

assign q0=q0_Q; assign q1=q1_Q; assign q2=q2_Q;
assign q3=q3_Q; assign q4=q4_Q; assign q5=q5_Q;

endmodule


//=================================================================
//
// Main_Timing
//
// Normal mode (Timing_Mode=0):
//   Phase 0 (Green)  = 30 s    Phase 1 (Yellow) = 5 s
//   Phase 2 (Red)    = 45 s    Phase 3 (Off)    = 5 s
//
// Rush Hour mode (Timing_Mode=1):
//   Phase 0 (Green)  = 45 s    Phase 1 (Yellow) = 5 s
//   Phase 2 (Red)    = 35 s    Phase 3 (Off)    = 5 s
//
// Inputs
//   Clock,               1-bit,  1 Hz clock
//   Reset,               1-bit,  resets counter at phase change
//   Timing_Mode,         1-bit,  0=Normal 1=Rush Hour
//   Light_Timing_Select, 2-bits, current phase index
//
// Output
//   Change_Light_Trigger, 1-bit, high one clock when phase expires
//
//=================================================================
module Main_Timing(Change_Light_Trigger, Clock, Reset, Timing_Mode, Light_Timing_Select);

output Change_Light_Trigger;
input  Clock;
input  Reset;
input  Timing_Mode;
input  [1:0] Light_Timing_Select;

wire q0, q1, q2, q3, q4, q5;
wire t5, t30, t35, t45;
wire norm_out, rush_out;

SixCounter counter (q0, q1, q2, q3, q4, q5, Clock, Reset);

// 45 s = 101101 
assign t45 = q5 & q3 & q2 & q0;
// 35 s = 100011 
assign t35 = q5 & q1 & q0;
// 30 s =011101 
assign t30 = q4 & q3 & q2 & q0;
//  5 s = 000101
assign t5  = q2 & q0;

// Normal:    Green=30s  Yellow=5s  Red=45s  Off=0
Multiplexer4 norm_mux (norm_out, t30, t5, t45, t5, Light_Timing_Select);
// Rush Hour: Green=45s  Yellow=5s  Red=35s  Off=0
Multiplexer4 rush_mux (rush_out, t45, t5, t35, t5, Light_Timing_Select);

Multiplexer2 mode_mux (Change_Light_Trigger, norm_out, rush_out, Timing_Mode);

endmodule


//=================================================================
//
// main_selector
//
// Sequences one Main Road direction: Green->Yellow->Red->repeat
// mode input allows opcode override of the auto-cycle.
//   mode 000=auto  001=Green  010=Yellow  011=Red  100=Off
//
// Inputs
//   Clock,       1-bit,  1 Hz clock
//   Reset,       1-bit,  async reset
//   Timing_Mode, 1-bit,  0=Normal 1=Rush Hour
//   Mode,        3-bits, opcode override
//
// Output
//   Color, 2-bits, 00=Green 01=Yellow 10=Red 11=Off
//
//=================================================================
module main_selector(Color, Mode, Clock, Reset, Timing_Mode);

output [1:0] Color;
input  [2:0] Mode;
input        Clock;
input        Reset;
input        Timing_Mode;

wire         trigger, time_q, wrap, rst_comb;
wire         c0, c1;
wire [1:0]   phase_count, phase_reg_q, mux_out, phase_cmb;

localparam [1:0] M_GREEN  = 2'b00;
localparam [1:0] M_YELLOW = 2'b01;
localparam [1:0] M_RED    = 2'b10;
localparam [1:0] M_OFF    = 2'b11;

assign rst_comb = Reset | time_q;

Main_Timing timer (trigger, Clock, rst_comb, Timing_Mode, phase_reg_q);

DflipFlop time_reg (time_q, , Clock, trigger, Reset, 1'b0, 1'b1);

assign wrap = Reset | (c1 & c0);
TwoCounter phase_ctr (c0, c1, time_q, wrap);

assign phase_cmb = {c1, c0};
DflipFlop #(2) count_reg (phase_count, , Clock, phase_cmb, Reset, 1'b0, 1'b1);

Multiplexer8 #(2) mode_mux (
    mux_out,
    phase_count, M_GREEN, M_YELLOW, M_RED, M_OFF, 2'b00, 2'b00, 2'b00,
    Mode);

DflipFlop #(2) color_reg (phase_reg_q, , Clock, mux_out, Reset, 1'b0, 1'b1);

assign Color = phase_reg_q;

endmodule


//=================================================================
//
// Main_Road
//
// North and South main_selectors 
//
// Inputs
//   Clock,       1-bit,  1 Hz clock
//   Mode_North,  3-bits, mode for North
//   Reset,       1-bit,  async reset
//   Mode_South,  3-bits, mode for South
//   Timing_Mode, 1-bit,  0=Normal 1=Rush Hour
//
// Outputs
//   Light_North, 3-bits, 100=G 010=Y 001=R 000=Off
//   Light_South, 3-bits
//
//=================================================================
module Main_Road(Light_North, Light_South, Clock, Mode_North, Reset, Mode_South, Timing_Mode);

output [2:0] Light_North;
output [2:0] Light_South;
input        Clock;
input  [2:0] Mode_North;
input        Reset;
input  [2:0] Mode_South;
input        Timing_Mode;

wire [1:0] n_color, s_color;
wire [2:0] n_mux_out, s_mux_out, n_reg_q, s_reg_q;

localparam [2:0] GREEN  = 3'b100;
localparam [2:0] YELLOW = 3'b010;
localparam [2:0] RED    = 3'b001;
localparam [2:0] OFF    = 3'b000;

main_selector north (n_color, Mode_North, Clock, Reset, Timing_Mode);
Multiplexer4 #(3) n_mux (n_mux_out, GREEN, YELLOW, RED, OFF, n_color);
DflipFlop    #(3) n_reg (n_reg_q,  , Clock, n_mux_out, Reset, 1'b0, 1'b1);
assign Light_North = n_reg_q;

main_selector south (s_color, Mode_South, Clock, Reset, Timing_Mode);
Multiplexer4 #(3) s_mux (s_mux_out, GREEN, YELLOW, RED, OFF, s_color);
DflipFlop    #(3) s_reg (s_reg_q,  , Clock, s_mux_out, Reset, 1'b0, 1'b1);
assign Light_South = s_reg_q;

endmodule


//=================================================================
//
// Side_Timing
//
// Same structure as Main_Timing for Side Road durations.
//
// Normal mode:    Red=45s  Green=30s Yellow 5
// Rush Hour mode: Red=60s  Green=20s Yellow=5s
//
// Inputs / Output same as Main_Timing.
//
//=================================================================
module Side_Timing(Change_Light_Trigger, Clock, Reset, Timing_Mode, Light_Timing_Select);

output Change_Light_Trigger;
input  Clock;
input  Reset;
input  Timing_Mode;
input  [1:0] Light_Timing_Select;

wire q0, q1, q2, q3, q4, q5;
wire t5, t20, t30, t40, t55;
wire norm_out, rush_out;

SixCounter counter (q0, q1, q2, q3, q4, q5, Clock, Reset);

// 55 s = 110111
assign t55 = q5 & q4 & q2 & q1 & q0;
// 40 s = 101000 
assign t40 = q5 & q3;
// 30 s = 011110 
assign t30 = q4 & q3 & q2 & q1;
// 20 s = 010100
assign t20 = q4 & q2;
//  5 s = 000101 
assign t5  = q2 & q0;

//The duplicate 5s at sel11 (Off phase) ensures the SixCounter resets so
// the next phase starts counting from 0.
Multiplexer4 norm_mux (norm_out, t40, t30, t5, t5, Light_Timing_Select);
Multiplexer4 rush_mux (rush_out, t55, t20, t5, t5, Light_Timing_Select);
Multiplexer2 mode_mux (Change_Light_Trigger, norm_out, rush_out, Timing_Mode);

endmodule


//=================================================================
//
// Side_selector
//
// Sequences one Side Road direction. Red->Green->Yellow->repeat
//
// Inputs
//   Clock,       1-bit,  1 Hz clock
//   Reset,       1-bit,  async reset
//   Timing_Mode, 1-bit,  0=Normal 1=Rush Hour
//   Mode,        3-bits, opcode override
//
// Output
//   Color, 2-bits, 00=Red 01=Green 10=Yellow 11=Off
//
//=================================================================
module Side_selector(Color, Mode, Clock, Reset, Timing_Mode);

output [1:0] Color;
input  [2:0] Mode;
input        Clock;
input        Reset;
input        Timing_Mode;

wire         trigger, time_q, wrap, rst_comb;
wire         c0, c1;
wire [1:0]   phase_count, phase_reg_q, mux_out, phase_cmb;

localparam [1:0] S_RED    = 2'b00;
localparam [1:0] S_GREEN  = 2'b01;
localparam [1:0] S_YELLOW = 2'b10;
localparam [1:0] S_OFF    = 2'b11;

assign wrap     = Reset | (c1 & c0);
// rst_comb resets the SixCounter inside Side_Timing after each phase fires
// so the next phase starts counting from 0 
assign rst_comb = Reset | time_q;

Side_Timing timer (trigger, Clock, rst_comb, Timing_Mode, phase_reg_q);

DflipFlop time_reg (time_q, , Clock, trigger, Reset, 1'b0, 1'b1);

TwoCounter phase_ctr (c0, c1, time_q, wrap);

assign phase_cmb = {c1, c0};
DflipFlop #(2) count_reg (phase_count, , Clock, phase_cmb, wrap, 1'b0, 1'b1);

Multiplexer8 #(2) mode_mux (
    mux_out,
    phase_count, S_RED, S_GREEN, S_YELLOW, S_OFF, 2'b00, 2'b00, 2'b00,
    Mode);

DflipFlop #(2) color_reg (phase_reg_q, , Clock, mux_out, wrap, 1'b0, 1'b1);

assign Color = phase_reg_q;

endmodule


//=================================================================
//
// Side_Road
//
// East and West Side_selectors 
//
// Inputs
//   Clock,      1-bit,  1 Hz clock
//   Reset,      1-bit,  async reset
//   Mode_East,  3-bits, mode for East
//   Mode_West,  3-bits, mode for West
//   Timing_Mode,1-bit,  0=Normal 1=Rush Hour
//
// Outputs
//   Light_East, 3-bits, 100=G 010=Y 001=R 000=Off
//   Light_West, 3-bits
//
//=================================================================
module Side_Road(Light_East, Light_West, Clock, Reset, Mode_East, Mode_West, Timing_Mode);

output [2:0] Light_East;
output [2:0] Light_West;
input        Clock;
input        Reset;
input  [2:0] Mode_East;
input  [2:0] Mode_West;
input        Timing_Mode;

wire [1:0] e_color, w_color;
wire [2:0] e_mux_out, w_mux_out, e_reg_q, w_reg_q;

localparam [2:0] GREEN  = 3'b100;
localparam [2:0] YELLOW = 3'b010;
localparam [2:0] RED    = 3'b001;
localparam [2:0] OFF    = 3'b000;

Side_selector east (e_color, Mode_East, Clock, Reset, Timing_Mode);
Multiplexer4 #(3) e_mux (e_mux_out, RED, GREEN, YELLOW, OFF, e_color);
DflipFlop    #(3) e_reg (e_reg_q,  , Clock, e_mux_out, Reset, 1'b0, 1'b1);
assign Light_East = e_reg_q;

Side_selector west (w_color, Mode_West, Clock, Reset, Timing_Mode);
Multiplexer4 #(3) w_mux (w_mux_out, RED, GREEN, YELLOW, OFF, w_color);
DflipFlop    #(3) w_reg (w_reg_q,  , Clock, w_mux_out, Reset, 1'b0, 1'b1);
assign Light_West = w_reg_q;

endmodule


//=================================================================
//
// OP_Selector
//
// Decodes 5-bit OPCodes into per-direction 3-bit mode overrides
// and system-level Reset and Timing_Mode signals.
//
// Mode output values (fed to Multiplexer8 in selectors):
//   000=auto  001=Green  010=Yellow  011=Red  100=Off
//
// Opcode bit roles:
//   [4] = main-road override flag
//   [3] = side-road override flag
//   [2:0] = operation select
//
// Inputs
//   OPCodes, 5-bits
//
// Outputs
//   Main_North,  3-bits
//   Main_South,  3-bits
//   Side_East,   3-bits
//   Side_West,   3-bits
//   Reset,       1-bit
//   Timing_Mode, 1-bit,  0=Normal 1=Rush Hour
//
//=================================================================
module OP_Selector(Main_North, Side_East, Reset, Timing_Mode, Main_South, Side_West, OPCodes);

output        Reset;
output        Timing_Mode;
output [2:0]  Main_North;
output [2:0]  Main_South;
output [2:0]  Side_East;
output [2:0]  Side_West;
input  [4:0]  OPCodes;

wire op4, op3, op2, op1, op0;
assign op4 = OPCodes[4];
assign op3 = OPCodes[3];
assign op2 = OPCodes[2];
assign op1 = OPCodes[1];
assign op0 = OPCodes[0];

// Main_North
assign Main_North[0] = (~op3 & ~op4 & ~op2 &  op0) | ( op2 &  op3 &  op1 & ~op0);
assign Main_North[1] = (~op3 & ~op4 & ~op2 &  op1) | ( op3 &  op2 &  op1);
assign Main_North[2] =   op4 & ~op2 & ~op0;

// Main_South
assign Main_South[0] = (~op3 & ~op4 &  op2 & ~op0) | ( op2 &  op1 & ~op0);
assign Main_South[1] = (~op3 & ~op4 &  op2 & ~op1 &  op0) | ( op3 &  op2 &  op1) | ( op2 &  op1 & ~op0);
assign Main_South[2] = (~op2 &  op4 & ~op1 & ~op0) | ( op4 &  op1 &  op0);

// Side_East
assign Side_East[0] = (~op2 &  op3 & ~op1 &  op0) | ( op3 &  op2 &  op1) | ( op2 &  op1 &  op0);
assign Side_East[1] = ( op3 & ~op2 & ~op1)         | ( op2 &  op3 &  op1 &  op0);
assign Side_East[2] =   op4 & ~op1 & ~op0;

// Side_West
assign Side_West[0] = ( op3 &  op2 &  op1) | ( op3 &  op2 & ~op0) | ( op3 &  op1 & ~op0);
assign Side_West[1] = ( op2 &  op3 & ~op1 & ~op0) | ( op3 &  op1 &  op0);
assign Side_West[2] = (~op2 &  op4 & ~op1 & ~op0) | ( op4 &  op2 &  op0);

// System signals
assign Reset       = ~op2 &  op4 & ~op1 &  op0;
assign Timing_Mode =  op2 &  op3 & ~op1 &  op0;

endmodule


//=================================================================
//
// RiseEdge_Detector
//
// Outputs a single-cycle HIGH pulse when input I transitions 0->1.
// Used by Breadboard to detect when OP_CODE first becomes zero,
// which triggers the Channel Lock interlock sequence.
//
// Inputs
//   I,     1-bit, signal to watch for rising edges
//   Clock, 1-bit, rising-edge clock
//
// Output
//   Output, 1-bit, high for one clock on each 0->1 edge of I
//
//=================================================================
module RiseEdge_Detector(Output, I, Clock);
 
output Output;
input  I;
input  Clock;
 
wire prev_Qn;
 
DflipFlop prev_reg (, prev_Qn, Clock, I, , 1'b0, 1'b1);
 
assign Output = I & prev_Qn;
 
endmodule


//=================================================================
//
// Breadboard
//
// Inputs
//   Clock,   1-bit,  1 Hz clock
//   OP_CODE, 5-bits, command opcode
//
// Outputs
//   North, South, East, West, 3-bits each
//
//   Light encoding: 100=Green 010=Yellow 001=Red 000=Off
//
// Channel Lock
//   chan_lock_q=0, warn_mux outputs All_red
//   chan_lock_q=1, warn_mux passes op_req_q through, then has
//the system show red lights for 3 seconds before resuming regular cycle
//=================================================================
module Breadboard(North, South, East, West, Clock, OP_CODE);

output [2:0] North;
output [2:0] South;
output [2:0] East;
output [2:0] West;
input        Clock;
input  [4:0] OP_CODE;

wire        reset_sig, timing_sig;
wire [2:0]  mode_n, mode_s, mode_e, mode_w;

//handles yellow blinking and changes back to reg cycle
wire [4:0]  op_reg_q;
wire [4:0]  warn_mux_out;
wire [4:0]  blink_mux_out;
wire [4:0]  ALL_OFF, ALL_RED, NOT_ALL_RED, GROUND;
wire [4:0]  xnor_bits;
wire [1:0]  warn_sel;
wire        zero_detect, zero_edge;
wire        and_clk;
wire        lock_c0, lock_c1, count_wrap;
wire        chan_lock_q, chan_lock_qn;
wire        detect_blink, delay_qn, blink_gate;

// ============== opcode constants =================
assign ALL_OFF     = 5'b10000;  // all lights dark
assign ALL_RED     = 5'b01110;  // all lights red
assign NOT_ALL_RED = ~ALL_RED;  // = 5'b10001 = Reset opcode (fires roads reset on transition)
assign GROUND      = 5'b00000;  // zero reference for XNOR detect

// register opcode to clock
DflipFlop #(5) op_reg (op_reg_q, , Clock, OP_CODE, , 1'b0, 1'b1);



//detect opcode 0
assign xnor_bits   = ~(GROUND ^ OP_CODE);
assign zero_detect = xnor_bits[0] & xnor_bits[1] & xnor_bits[2]
                   & xnor_bits[3] & xnor_bits[4];

RiseEdge_Detector zero_edge_det (zero_edge, zero_detect, Clock);

// count consecutive zero-opcode clocks; gated clock advances only when OP_CODE=0
assign and_clk    = zero_detect & Clock;
TwoCounter lock_ctr (lock_c0, lock_c1, and_clk, zero_edge);
assign count_wrap = lock_c1 & lock_c0;  // pulses high at count=3
 
DflipFlop chan_lock (
    chan_lock_q, chan_lock_qn,
    count_wrap, chan_lock_qn,
    zero_edge, 1'b0, chan_lock_qn);


// Warning_Mux select: {zero_edge, chan_lock_q}
//   0, interlock (Q=0, no edge)    -> All_Red
//   1, channel open (Q=1, no edge) -> op_reg_q (normal pass-through)
//   2, transition (edge fires)     -> NOT_ALL_RED (Reset opcode, clears roads)
//   3, unused
assign warn_sel = {zero_edge, chan_lock_q};
Multiplexer4 #(5) warn_mux (
    warn_mux_out,
    ALL_RED,     // sel=00
    op_reg_q,    // sel=01
    NOT_ALL_RED, // sel=10
    5'b00000,    // sel=11 (unused)
    warn_sel);

// ============ Blinking Yellow ===========
 
// Detect opcode 5'b01111: bits[3:0] all 1, bit[4] = 0
assign detect_blink = warn_mux_out[0] & warn_mux_out[1]
                    & warn_mux_out[2] & warn_mux_out[3]
                    & ~warn_mux_out[4];
 
// delay flipflop self-toggles every clock to create alternating blink rhythm
DflipFlop delay_ff (, delay_qn, Clock, delay_qn, , 1'b0, 1'b1);
assign blink_gate = detect_blink & delay_qn;
 
// Blinking mux: when blink_gate=1 output All_Off, otherwise pass through
Multiplexer2 #(5) blink_mux (blink_mux_out, warn_mux_out, ALL_OFF, blink_gate);
 

OP_Selector op_dec (
    mode_n, mode_e, reset_sig, timing_sig,
    mode_s, mode_w, blink_mux_out);

Main_Road mr (North, South, Clock, mode_n, reset_sig, mode_s, timing_sig);
Side_Road sr (East,  West,  Clock, reset_sig, mode_e, mode_w, timing_sig);

endmodule


//=================================================================
//
// TestBench
//
// Runs normal auto-cycle (00000) then Rush Hour (01101)
// A reset pulse is applied at start to initialize all registers.
//
// Sequence:
//   1. Reset pulse to initialize all registers
//   2. Normal auto-cycle (OP_CODE = 00000)  100 s
//   3. Rush Hour        (OP_CODE = 01101)  100 s
//   4. Warning mode     (OP_CODE = 01110)   10 s  all lights red
//   5. Blinking Yellow  (OP_CODE = 01111)   10 s  yellow/off alternate
//   6. Channel Lock test: override -> back to auto-cycle -> 3s red -> normal
//
// Output per second:
//   [LOAD] opcode change notification
//   [IN]   current input values
//   [SEC]  elapsed seconds, light states, and status
//   [OUT]  final state summary
//   [TEST] incomplete feature notices
//
//=================================================================
module TestBench();
parameter NORMAL_SECS = 100;
parameter RUSH_SECS   = 100;
parameter WARN_SECS    = 10;
parameter BLINK_SECS   = 10;
 

reg        clk;
reg  [4:0] OP_CODE;
wire [2:0] north, south, east, west;

integer    seconds;
integer    status_err;

Breadboard dut (north, south, east, west, clk, OP_CODE);

// 1 clock edge = 1 simulated second
always #50 clk = ~clk;

always @(posedge clk) seconds = seconds + 1;

// Print one row: seconds + light states + status check
task print_row;
begin
    status_err = 0;
    if (north !== 3'b100 && north !== 3'b010 &&
        north !== 3'b001 && north !== 3'b000) status_err = 1;
    if (south !== 3'b100 && south !== 3'b010 &&
        south !== 3'b001 && south !== 3'b000) status_err = 1;
    if (east  !== 3'b100 && east  !== 3'b010 &&
        east  !== 3'b001 && east  !== 3'b000) status_err = 1;
    if (west  !== 3'b100 && west  !== 3'b010 &&
        west  !== 3'b001 && west  !== 3'b000) status_err = 1;

    if (status_err)
        $display("  %4d s  | N=%03b | S=%03b | E=%03b | W=%03b | [STATUS] ERROR: invalid state",
                 seconds, north, south, east, west);
    else
        $display("  %4d s  | N=%03b | S=%03b | E=%03b | W=%03b | OK",
                 seconds, north, south, east, west);
end
endtask

// Print input summary
task print_inputs;
    input [4:0] op;
    input       rst;
    input       tmode;
begin
    $display("[LOAD] Opcode loaded  : %05b", op);
    $display("[IN  ] Reset          : %b", rst);
    $display("[IN  ] Timing_Mode    : %b  (0=Normal, 1=Rush Hour)", tmode);
    $display("[IN  ] Mode_N/S/E/W   : driven by OP_Selector from opcode");
end
endtask

initial begin
    clk     = 0;
    OP_CODE = 5'b00000;
    seconds = 0;

    $display("==========================================================");
    $display("  Traffic Light Controller - Simulation");
    $display("  100=Green  010=Yellow  001=Red  000=Off");
    $display("==========================================================");

    // apply reset for 2 clocks to initialize all registers
    $display("[IN  ] Applying reset pulse...");
    OP_CODE = 5'b10001; // Reset opcode
    @(posedge clk); #1;
    @(posedge clk); #1;
    OP_CODE = 5'b00000;
    //wait for channel lock to clear before regular use
    @(posedge clk); #1;
    
    @(posedge clk); #1;
    $display("[IN  ] Reset released. Starting normal auto-cycle.\n\n");
    seconds = 0; // restart second count from 0

    // Normal Cycle
    $display("----------------------------------------------------------");
    $display("  NORMAL AUTO-CYCLE  (OP_CODE = 00000)");
    $display("  Main Green=30s  Yellow=5s  Red=45s");
    $display("  Side Red=40s    Yellow=5s");
    $display("----------------------------------------------------------");
    $display("  Time    | North | South | East  | West  | Status");
    $display("----------------------------------------------------------");
    print_inputs(5'b00000, 1'b0, 1'b0);
    $display("----------------------------------------------------------");

    repeat(NORMAL_SECS) begin
        @(posedge clk); #1;
        print_row;
    end

    $display("==========================================================");
    $display("[OUT] End of Normal cycle at %0d s", seconds);
    $display("[OUT] North=%03b  South=%03b  East=%03b  West=%03b",
             north, south, east, west);
    $display("==========================================================\n\n");

    // Rush Hour Cycle 
    // Reset both roads first so they restart in sync from phase 0
    $display("[IN  ] Applying reset to resync roads before Rush Hour...");
    OP_CODE = 5'b10001;         // Reset opcode:
    @(posedge clk); #1;
    @(posedge clk); #1;
    // Timing_Mode = op2 & op3 & ~op1 & op0 -> 5'b01101
    OP_CODE = 5'b01101;
    @(posedge clk); #1;
    seconds = 0;

    $display("----------------------------------------------------------");
    $display("  RUSH HOUR CYCLE  (OP_CODE = 01101)");
    $display("  Main Green=45s  Yellow=5s  Red=35s");
    $display("  Side Red=55s    Yellow=5s");
    $display("----------------------------------------------------------");
    $display("  Time    | North | South | East  | West  | Status");
    $display("----------------------------------------------------------");
    print_inputs(5'b01101, 1'b0, 1'b1);
    $display("----------------------------------------------------------");

    repeat(RUSH_SECS) begin
        @(posedge clk); #1;
        print_row;
    end

    $display("==========================================================");
    $display("[OUT] End of Rush Hour cycle at %0d s", seconds);
    $display("[OUT] North=%03b  South=%03b  East=%03b  West=%03b",
             north, south, east, west);
    $display("==========================================================\n\n");

    //warning mode, all red
    OP_CODE = 5'b01110;
    @(posedge clk); #1;
    seconds = 0;
 
    $display("----------------------------------------------------------");
    $display("  WARNING MODE  (OP_CODE = 01110)");
    $display("  Expected: all lights Red (001) every second.");
    $display("----------------------------------------------------------");
    $display("  Time    | North | South | East  | West  | Status");
    $display("----------------------------------------------------------");
    print_inputs(5'b01110, 1'b0, 1'b0);
    $display("----------------------------------------------------------");
 
    repeat(WARN_SECS) begin
        @(posedge clk); #1;
        print_row;
    end
 
    $display("==========================================================");
    $display("[OUT] End of Warning mode at %0d s", seconds);
    $display("[OUT] North=%03b  South=%03b  East=%03b  West=%03b",
             north, south, east, west);
    $display("==========================================================\n\n");
 
    //Blinking yellow
    OP_CODE = 5'b01111;
    @(posedge clk); #1;
    seconds = 0;
 
    $display("----------------------------------------------------------");
    $display("  BLINKING YELLOW  (OP_CODE = 01111)");
    $display("  Expected: lights alternate Yellow (010) and Off (000).");
    $display("----------------------------------------------------------");
    $display("  Time    | North | South | East  | West  | Status");
    $display("----------------------------------------------------------");
    print_inputs(5'b01111, 1'b0, 1'b0);
    $display("----------------------------------------------------------");
 
    repeat(BLINK_SECS) begin
        @(posedge clk); #1;
        print_row;
    end
 
    $display("==========================================================");
    $display("[OUT] End of Blinking Yellow at %0d s", seconds);
    $display("[OUT] North=%03b  South=%03b  East=%03b  West=%03b",
             north, south, east, west);
    $display("==========================================================\n\n");
 
    //demonstrates how the system goes to red for a few seconds before resuming normal cycles
    OP_CODE = 5'b01110;   // start in Warning (non-zero override)
    @(posedge clk); #1;
    seconds = 0;
 
    $display("----------------------------------------------------------");
    $display("  CHANNEL LOCK DEMO");
    $display("  Switching from Warning (01110) to Auto-Cycle (00000).");
    $display("  Expect: 1s Reset -> 3s All-Red -> Normal cycle.");
    $display("----------------------------------------------------------");
    $display("  Time    | North | South | East  | West  | Status");
    $display("----------------------------------------------------------");
 
    OP_CODE = 5'b01110;
    @(posedge clk); #1;
    seconds = 0;
    print_inputs(5'b01110, 1'b0, 1'b0);
    $display("[IN  ] Holding Warning for 3s then switching to Auto-Cycle...");
    @(posedge clk); #1; print_row;
    @(posedge clk); #1; print_row;
    @(posedge clk); #1; print_row;
 
    $display("[LOAD] Switching OP_CODE to 00000 (Auto-Cycle)");
    OP_CODE = 5'b00000;
    @(posedge clk); #1;
    seconds = 0;
    print_inputs(5'b00000, 1'b0, 1'b0);
    $display("[IN  ] Expecting 1s Reset, 3s All-Red, then Green...");
    $display("----------------------------------------------------------");
 
    repeat(10) begin
        @(posedge clk); #1;
        print_row;
    end
 
    $display("==========================================================");
    $display("[OUT] End of Channel Lock Demo at %0d s", seconds);
    $display("[OUT] North=%03b  South=%03b  East=%03b  West=%03b",
             north, south, east, west);
    $display("==========================================================");

    //Show individual control of lights
    $display("----------------------------------------------------------");
    $display("  OPCODE SCAN - Individual Light Override Test");
    $display("  Each opcode held for 5 seconds (2s propagation + 3s observation).");
    $display("  Other directions show current mid-cycle state.");
    $display("----------------------------------------------------------");
    $display("  Time    | North | South | East  | West  | Status");
    $display("----------------------------------------------------------");
 
    // Opcode 1: Main North Green
    $display("[LOAD] OP=00001  Main North Green");
    OP_CODE = 5'b00001; @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
 
    // Opcode 2: Main North Yellow
    $display("[LOAD] OP=00010  Main North Yellow");
    OP_CODE = 5'b00010; @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
 
    // Opcode 3: Main North Red
    $display("[LOAD] OP=00011  Main North Red");
    OP_CODE = 5'b00011; @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
 
    // Opcode 4: Main South Green
    $display("[LOAD] OP=00100  Main South Green");
    OP_CODE = 5'b00100; @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
 
    // Opcode 5: Main South Yellow
    $display("[LOAD] OP=00101  Main South Yellow");
    OP_CODE = 5'b00101; @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
 
    // Opcode 6: Main South Red
    $display("[LOAD] OP=00110  Main South Red");
    OP_CODE = 5'b00110; @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
 
    // Opcode 7: Side East Red
    $display("[LOAD] OP=00111  Side East Red");
    OP_CODE = 5'b00111; @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
 
    // Opcode 8: Side East Green
    $display("[LOAD] OP=01000  Side East Green");
    OP_CODE = 5'b01000; @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
 
    // Opcode 9: Side East Yellow
    $display("[LOAD] OP=01001  Side East Yellow");
    OP_CODE = 5'b01001; @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
 
    // Opcode 10: Side West Red
    $display("[LOAD] OP=01010  Side West Red");
    OP_CODE = 5'b01010; @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
 
    // Opcode 11: Side West Green
    $display("[LOAD] OP=01011  Side West Green");
    OP_CODE = 5'b01011; @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
 
    // Opcode 12: Side West Yellow
    $display("[LOAD] OP=01100  Side West Yellow");
    OP_CODE = 5'b01100; @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
 
    // Opcode 16: All Off
    $display("[LOAD] OP=10000  All Off");
    OP_CODE = 5'b10000; @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
 
    // Opcode 17: Reset
    $display("[LOAD] OP=10001  Reset");
    OP_CODE = 5'b10001; @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
 
    // Opcode 18: Main North Off
    $display("[LOAD] OP=10010  Main North Off");
    OP_CODE = 5'b10010; @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
 
    // Opcode 19: Main South Off
    $display("[LOAD] OP=10011  Main South Off");
    OP_CODE = 5'b10011; @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
 
    // Opcode 20: Side East Off
    $display("[LOAD] OP=10100  Side East Off");
    OP_CODE = 5'b10100; @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
 
    // Opcode 21: Side West Off
    $display("[LOAD] OP=10101  Side West Off");
    OP_CODE = 5'b10101; @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
                         @(posedge clk); #1; print_row;
 
    $display("==========================================================");
    $display("[OUT] End of Opcode Scan");
    $display("[OUT] North=%03b  South=%03b  East=%03b  West=%03b",
             north, south, east, west);
    $display("==========================================================");
 
    $finish;
end

endmodule