# Assignment 3 – Hexadecimal to 7-Segment Decoder (Behavioral Modelling)

![Verilog](https://img.shields.io/badge/HDL-Verilog-blue) ![Simulator](https://img.shields.io/badge/simulated%20with-Icarus%20Verilog%2012-success) ![Course](https://img.shields.io/badge/course-EEM4005-orange) ![Style](https://img.shields.io/badge/modelling-behavioral-8957e5) ![Tests](https://img.shields.io/badge/self--checking%20tests-16%20passed-brightgreen)

A combinational **4-bit hexadecimal → 7-segment** decoder. It is written behaviourally with `always @(*)` and a `case` statement and shows all sixteen hex characters `0–9 A b C d E F` on a common-cathode style display (`1` = segment lit).

![Rendered digits](images/digits.png)
*The 16 glyphs above are drawn from the `seg_out` values produced by the simulation.*

## Table of contents
1. [Specification](#specification)
2. [Segment mapping](#segment-mapping)
3. [Design](#design)
4. [Testbench](#testbench)
5. [Results](#results)
6. [Running it yourself](#running-it-yourself)
7. [Repository layout](#repository-layout)

## Specification

| Port | Dir | Width | Description |
|---|---|:-:|---|
| `hex_in` | in | 4 | hexadecimal digit to display |
| `seg_out` | out (`reg`) | 7 | segment drive: bit 0 = **a**, bit 1 = **b** … bit 6 = **g**; `1` lights the segment |

![Segment naming](images/segments.png)

## Segment mapping

| hex_in | binary | seg_out `gfedcba` | hex | segments lit | glyph |
|:-:|:-:|:-:|:-:|:-:|:-:|
| `0` | `0000` | `0111111` | `3F` | abcdef | **0** |
| `1` | `0001` | `0000110` | `06` | bc | **1** |
| `2` | `0010` | `1011011` | `5B` | abdeg | **2** |
| `3` | `0011` | `1001111` | `4F` | abcdg | **3** |
| `4` | `0100` | `1100110` | `66` | bcfg | **4** |
| `5` | `0101` | `1101101` | `6D` | acdfg | **5** |
| `6` | `0110` | `1111101` | `7D` | acdefg | **6** |
| `7` | `0111` | `0000111` | `07` | abc | **7** |
| `8` | `1000` | `1111111` | `7F` | abcdefg | **8** |
| `9` | `1001` | `1101111` | `6F` | abcdfg | **9** |
| `A` | `1010` | `1110111` | `77` | abcefg | **A** |
| `B` | `1011` | `1111100` | `7C` | cdefg | **b** |
| `C` | `1100` | `0111001` | `39` | adef | **C** |
| `D` | `1101` | `1011110` | `5E` | bcdeg | **d** |
| `E` | `1110` | `1111001` | `79` | adefg | **E** |
| `F` | `1111` | `1110001` | `71` | aefg | **F** |

The same table as a matrix (rows = input, columns = segment, red = lit):

![Segment matrix](images/segment_matrix.png)

## Design

Key design decisions:

* `always @(*)` makes the block sensitive to every input, so it synthesises to pure combinational logic.
* The `case` has a **`default`** branch (all segments off) – every path assigns `seg_out`, so **no latch** is inferred. (All 16 input values are covered, the default guards against `x`/`z` inputs.)
* One 7-bit constant per digit, written `gfedcba` so the bit pattern can be read like the picture of the display.

```mermaid
flowchart LR
    H["hex_in[3:0]"] --> C{"always @(*)<br/>case (hex_in)"}
    C --> S["seg_out[6:0]<br/>g f e d c b a"]
```

<details>
<summary><b>design.v</b> (click to expand)</summary>

```verilog
`timescale 1ns/1ps

// EEM4005 - Odev 3
// 7-segment decoder - Davranissal (Behavioral) Modelleme
// seg_out[0]=a, [1]=b, [2]=c, [3]=d, [4]=e, [5]=f, [6]=g ; 1 = segment yanar

module seven_seg_decoder (
    input      [3:0] hex_in,
    output reg [6:0] seg_out
);

    always @(*) begin
        case (hex_in)
            //                   gfedcba
            4'h0:    seg_out = 7'b0111111;  // 0
            4'h1:    seg_out = 7'b0000110;  // 1
            4'h2:    seg_out = 7'b1011011;  // 2
            4'h3:    seg_out = 7'b1001111;  // 3
            4'h4:    seg_out = 7'b1100110;  // 4
            4'h5:    seg_out = 7'b1101101;  // 5
            4'h6:    seg_out = 7'b1111101;  // 6
            4'h7:    seg_out = 7'b0000111;  // 7
            4'h8:    seg_out = 7'b1111111;  // 8
            4'h9:    seg_out = 7'b1101111;  // 9
            4'hA:    seg_out = 7'b1110111;  // A
            4'hB:    seg_out = 7'b1111100;  // b
            4'hC:    seg_out = 7'b0111001;  // C
            4'hD:    seg_out = 7'b1011110;  // d
            4'hE:    seg_out = 7'b1111001;  // E
            4'hF:    seg_out = 7'b1110001;  // F
            default: seg_out = 7'b0000000;  // beklenmedik giris: hepsi sonuk
        endcase
    end

endmodule
```
</details>

## Testbench

`testbench.v` is **self-checking and exhaustive**: it sweeps all 16 input values (10 ns each) and compares `seg_out` against a separately written expected-pattern table. It prints one line per vector and a final verdict.

<details>
<summary><b>testbench.v</b> (click to expand)</summary>

```verilog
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
```
</details>

## Results

```text
Toplam 16 test uygulandi, hata sayisi = 0
SONUC: BASARILI            (= "16 tests applied, 0 errors – PASSED")
```

![Waveform](images/waveform.png)

## Running it yourself

```bash
iverilog -g2012 -o sim design.v testbench.v
vvp sim
```

## Repository layout

```text
.
├── design.v        # seven_seg_decoder (behavioral)
├── testbench.v     # exhaustive self-checking testbench
├── images/         # rendered digits, segment matrix, waveform
└── README.md
```

## Author

**Beril TATLI** – Student ID 240603062 – EEM4005 Verilog HDL course.
