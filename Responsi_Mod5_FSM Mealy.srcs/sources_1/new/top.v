`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 19.05.2026 08:01:30
// Design Name: 
// Module Name: top
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


// ============================================================
// top.v - Automatic Door Controller (FSM Mealy)
// Board  : Nexys A7-100T
// Format : wX yX StXX di 7-Segment
// Input  : sw0 = sensor/tombol (w)
//          btnc = Enter (pindah state manual)
//          btnd = Reset
// Output : led_y  = output y (LD0)
//          led_hb = heartbeat (LD15)
//          seg/an = 7-segment display
// ============================================================
module top(
    input  wire       clk_100MHz,  // Pin E3
    input  wire       sw0,         // SW0  - Input w (sensor pintu)
    input  wire       btnc,        // BTNC - Enter (pindah state)
    input  wire       btnd,        // BTND - Reset
    output wire       led_y,       // LD0  - Output y
    output wire       led_hb,      // LD15 - Heartbeat
    output wire [6:0] seg,         // Katoda 7-segment
    output wire [7:0] an           // Anoda 7-segment
);

    wire enter_p, rst_l, y;
    wire [1:0] st;

    // 1. Debouncer tombol Enter (BTNC) ? pulse sekali tekan
    debouncer db_e (
        .clk       (clk_100MHz),
        .btn_in    (btnc),
        .btn_pulse (enter_p),
        .btn_level ()
    );

    // 2. Debouncer tombol Reset (BTND) ? level stabil
    debouncer db_r (
        .clk       (clk_100MHz),
        .btn_in    (btnd),
        .btn_pulse (),
        .btn_level (rst_l)
    );

    // 3. Heartbeat LED LD15 (berkedip tiap 2 detik)
    clock_divider hb (
        .clk_100MHz (clk_100MHz),
        .reset      (rst_l),
        .ce_2s      (),
        .led_hb     (led_hb)
    );

    // 4. Logika FSM Mealy - Automatic Door Controller
    fsm_mealy fsm (
        .clk           (clk_100MHz),
        .reset         (rst_l),
        .ce            (enter_p),
        .w             (sw0),
        .y             (y),
        .state_display (st)
    );

    // 5. Tampilan 7-Segment: wX yX StXX
    display disp (
        .clk   (clk_100MHz),
        .w_in  (sw0),
        .y_out (y),
        .state (st),
        .seg   (seg),
        .an    (an)
    );

    assign led_y = y;

endmodule
