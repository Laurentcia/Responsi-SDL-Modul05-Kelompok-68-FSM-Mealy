`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 19.05.2026 08:07:40
// Design Name: 
// Module Name: debouncer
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
// debouncer.v - Filter bouncing tombol fisik (~10 ms)
// btn_pulse : satu denyut clock saat tombol pertama kali stabil
// btn_level : sinyal stabil terus-menerus (dipakai untuk Reset)
// ============================================================
module debouncer(
    input  wire clk,
    input  wire btn_in,
    output reg  btn_pulse, // Rising-edge one-shot
    output reg  btn_level  // Sinyal stabil (level)
);

    reg [19:0] count;
    reg        btn_stable;
    reg        btn_sync_0, btn_sync_1;
    reg        btn_prev;

    always @(posedge clk) begin
        // Sinkronisasi 2-stage untuk mencegah metastability
        btn_sync_0 <= btn_in;
        btn_sync_1 <= btn_sync_0;

        // Hitung lama sinyal stabil (?10 ms pada 100 MHz)
        if (btn_sync_1 == btn_stable) begin
            count <= 0;
        end else begin
            count <= count + 1;
            if (count == 20'd1_000_000) begin
                btn_stable <= btn_sync_1;
            end
        end

        btn_level <= btn_stable;
        btn_prev  <= btn_stable;
        btn_pulse <= (btn_stable && !btn_prev); // Aktif 1 cycle saja
    end

endmodule
