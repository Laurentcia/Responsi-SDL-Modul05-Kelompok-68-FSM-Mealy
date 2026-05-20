`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 19.05.2026 08:02:38
// Design Name: 
// Module Name: fsm_mealy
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
// fsm_mealy.v - Logika FSM Mealy Automatic Door Controller
//
// State  : S0=Tertutup  S1=Membuka  S2=Terbuka  S3=Menutup
// Input  : w  (sw0) ? 0 = tidak ada orang, 1 = ada orang / tekan tombol
// Output : y        ? 0 = motor diam / tutup,  1 = motor buka
//
// Tabel State:
// ??????????????????????????????????????????????
// ? Curr ? Next(w=0)? Next(w=1)? y(w=0)? y(w=1)?
// ??????????????????????????????????????????????
// ? S0   ? S0       ? S1       ?  0    ?  1    ? ? ada orang ? buka
// ? S1   ? S2       ? S1       ?  1    ?  1    ? ? sedang membuka
// ? S2   ? S3       ? S2       ?  0    ?  0    ? ? terbuka penuh, tunggu
// ? S3   ? S0       ? S1       ?  0    ?  1    ? ? sedang menutup
// ??????????????????????????????????????????????
//
// Ciri khas Mealy: output y ditentukan oleh state SEKARANG + input w
// ============================================================
module fsm_mealy(
    input  wire       clk,
    input  wire       reset,
    input  wire       ce,            // Dari btn_pulse Enter (BTNC)
    input  wire       w,             // Input sensor/tombol (SW0)
    output reg        y,             // Output motor (0=diam/tutup, 1=buka)
    output wire [1:0] state_display  // Untuk 7-segment
);

    // Definisi State
    parameter S0 = 2'b00; // Pintu Tertutup (idle)
    parameter S1 = 2'b01; // Pintu sedang Membuka
    parameter S2 = 2'b10; // Pintu Terbuka penuh (menunggu)
    parameter S3 = 2'b11; // Pintu sedang Menutup

    reg [1:0] curr, next;

    assign state_display = curr;

    // ?? Bagian Sequential ??????????????????????????????????
    // State hanya berubah saat tombol Enter ditekan (ce = pulse)
    always @(posedge clk or posedge reset) begin
        if (reset)    curr <= S0;
        else if (ce)  curr <= next;
    end

    // ?? Bagian Combinational ???????????????????????????????
    // Next state & output Mealy (bergantung curr DAN w)
    always @(*) begin
        next = curr;   // default: tetap di state sekarang
        y    = 1'b0;   // default output: diam

        case (curr)

            S0: begin   // Pintu Tertutup
                if (w) begin
                    next = S1;   // Ada orang ? mulai buka
                    y    = 1'b1; // Motor buka
                end else begin
                    next = S0;   // Tidak ada ? tetap tutup
                    y    = 1'b0;
                end
            end

            S1: begin   // Pintu sedang Membuka
                // Output y=1 selama proses membuka (w apapun)
                y = 1'b1;
                if (w) begin
                    next = S1;   // Masih ada orang ? terus buka
                end else begin
                    next = S2;   // Selesai membuka ? ke terbuka penuh
                end
            end

            S2: begin   // Pintu Terbuka Penuh - menunggu
                y = 1'b0; // Motor diam
                if (w) begin
                    next = S2;   // Masih ada orang ? tetap terbuka
                end else begin
                    next = S3;   // Tidak ada orang ? mulai menutup
                end
            end

            S3: begin   // Pintu sedang Menutup
                if (w) begin
                    next = S1;   // Orang muncul lagi! ? balik buka
                    y    = 1'b1; // Motor buka (Mealy: output saat transisi)
                end else begin
                    next = S0;   // Selesai menutup ? kembali idle
                    y    = 1'b0;
                end
            end

            default: begin
                next = S0;
                y    = 1'b0;
            end

        endcase
    end

endmodule
