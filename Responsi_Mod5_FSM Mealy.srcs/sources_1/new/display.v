`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 19.05.2026 08:03:50
// Design Name: 
// Module Name: display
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
// display.v - Kendali 7-Segment Nexys A7
// Format tampilan: w X  y X  S t X X
//   Digit 7 : 'w'           (huruf w)
//   Digit 6 : nilai w (0/1)
//   Digit 5 : 'y'           (huruf y)
//   Digit 4 : nilai y (0/1)
//   Digit 3 : 'S'
//   Digit 2 : 't'
//   Digit 1 : '0'           (padding label "St")
//   Digit 0 : nilai state biner (0-3)
// ============================================================
module display(
    input  wire       clk,
    input  wire       w_in,
    input  wire       y_out,
    input  wire [1:0] state,
    output reg  [6:0] seg,   // Katoda CA-CG (active low segment)
    output reg  [7:0] an     // Anoda AN0-AN7 (active low digit)
);

    reg  [16:0] scan;
    wire [2:0]  sel = scan[16:14];

    always @(posedge clk) scan <= scan + 1;

    always @(*) begin
        an      = 8'b11111111; // Matikan semua digit
        an[sel] = 1'b0;        // Aktifkan digit yang sedang dipilih

        case (sel)
            3'd7: seg = 7'b1100011;  // Huruf 'w'

            3'd6: seg = (w_in) ? 7'b1111001   // Angka '1'
                                : 7'b1000000;  // Angka '0'

            3'd5: seg = 7'b0010001;  // Huruf 'y'

            3'd4: seg = (y_out) ? 7'b1111001   // Angka '1'
                                 : 7'b1000000;  // Angka '0'

            3'd3: seg = 7'b0010010;  // Huruf 'S'

            3'd2: seg = 7'b0000111;  // Huruf 't'

            3'd1: seg = 7'b1000000;  // Angka '0' (padding "St0")

            3'd0: begin              // Nilai state biner
                case (state)
                    2'b00:   seg = 7'b1000000; // '0'
                    2'b01:   seg = 7'b1111001; // '1'
                    2'b10:   seg = 7'b0100100; // '2'
                    2'b11:   seg = 7'b0110000; // '3'
                    default: seg = 7'b1111111; // Blank
                endcase
            end

            default: seg = 7'b1111111; // Blank
        endcase
    end

endmodule
