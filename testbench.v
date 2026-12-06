`timescale 1ns/1ps

module testbench;

    reg  [3:0] hex_in;
    wire [6:0] seg_out;
    reg  [6:0] beklenen [0:15];
    integer i;
    integer errors;

    // Test edilecek modul
    seven_seg_decoder uut (.hex_in(hex_in), .seg_out(seg_out));

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, testbench);
        errors = 0;

        // Bagimsiz beklenen segment tablosu (gfedcba)
        beklenen[0]  = 7'b0111111; beklenen[1]  = 7'b0000110;
        beklenen[2]  = 7'b1011011; beklenen[3]  = 7'b1001111;
        beklenen[4]  = 7'b1100110; beklenen[5]  = 7'b1101101;
        beklenen[6]  = 7'b1111101; beklenen[7]  = 7'b0000111;
        beklenen[8]  = 7'b1111111; beklenen[9]  = 7'b1101111;
        beklenen[10] = 7'b1110111; beklenen[11] = 7'b1111100;
        beklenen[12] = 7'b0111001; beklenen[13] = 7'b1011110;
        beklenen[14] = 7'b1111001; beklenen[15] = 7'b1110001;

        // 0 - F arasi tum girisler, 10 ns araliklarla
        for (i = 0; i < 16; i = i + 1) begin
            hex_in = i[3:0];
            #5;
            if (seg_out !== beklenen[i]) begin
                errors = errors + 1;
                $display("HATA: hex_in=%h seg_out(gfedcba)=%b beklenen=%b", hex_in, seg_out, beklenen[i]);
            end
            $display("t=%0t ns | hex_in=%h | seg_out(gfedcba)=%b", $time, hex_in, seg_out);
            #5;
        end

        $display("--------------------------------------------------");
        $display("Toplam 16 test uygulandi, hata sayisi = %0d", errors);
        if (errors == 0) $display("SONUC: BASARILI");
        else             $display("SONUC: BASARISIZ");
        $finish;
    end

endmodule
