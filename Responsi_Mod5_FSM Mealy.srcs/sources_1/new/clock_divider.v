`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 19.05.2026 08:06:37
// Design Name: 
// Module Name: clock_divider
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
// clock_divider.v - Generator clock enable & heartbeat LED
// ce_2s  : pulse aktif 1 clock-cycle tiap 2 detik
// led_hb : toggle tiap 2 detik ? LED berkedip 0.5 Hz
// ============================================================
module clock_divider(
    input  wire clk_100MHz,
    input  wire reset,
    output reg  ce_2s,    // Clock enable ke FSM (dipakai opsional)
    output reg  led_hb    // Heartbeat LD15
);

    localparam MAX = 200_000_000; // 100 MHz × 2 s

    reg [27:0] count;

    always @(posedge clk_100MHz or posedge reset) begin
        if (reset) begin
            count  <= 0;
            ce_2s  <= 0;
            led_hb <= 0;
        end else begin
            if (count >= MAX - 1) begin
                count  <= 0;
                ce_2s  <= 1;
                led_hb <= ~led_hb;
            end else begin
                ce_2s <= 0;
                count <= count + 1;
            end
        end
    end

endmodule
