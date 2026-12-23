# Unitate de detecție și evitare a hazardurilor pentru MIPS pipeline

Proiect la **Structura sistemelor de calcul** (UTCN, Departamentul de Calculatoare, 2026-2027).
Student: Pușcă Timeea Nicole, grupa 30233. Profesor îndrumător: Neagu Mădalin.

Procesor MIPS pe 32 de biți, cu pipeline în 5 etape (IF, ID, EX, MEM, WB), scris în VHDL structural, cu rezolvare hardware a hazardurilor de date și de control. Țintă: placa **Digilent Basys 3** (`xc7a35tcpg236-1`), Vivado.

## Ce face

| Mecanism | Implementare |
|---|---|
| Hazarduri de date (RAW) | `forwarding_unit` + 2 × `operand_mux`: operanzii ALU vin din EX/MEM, MEM/WB sau din registre |
| Load-use | `hazard_detection_unit`: stall de 1 ciclu (blochează PC și IF/ID, golește ID/EX) |
| Hazarduri de control | `branch_adder` (adresa în ID), `branch_predictor`, `branch_control` (verificare în EX, flush) |
| Predicție statică | „not taken” |
| Predicție dinamică | BHT cu 16 contoare saturate pe 2 biți, indexate cu biții 5..2 din PC+4, inițial „weakly not taken” (01) |
| Măsurare | `cycle_counter`: ciclii până când primul `sw` ajunge în MEM |

Instrucțiuni suportate: tip R, `addi`, `ori`, `lw`, `sw`, `beq`, `bgez`, `j`.

Penalizări: salt not-taken corect 0 cicli, taken corect 1, predicție greșită 2, `j` 1, load-use 1.

## Structura proiectului

| Fișier | Rol |
|---|---|
| `test_env.vhd` | modulul de nivel superior: conectează toate componentele și placa |
| `IFetch.vhd`, `ID.vhd`, `UC.vhd`, `EX.vhd`, `MEM.vhd` | etapele procesorului și unitatea de control (conțin și memoria de instrucțiuni, în `IFetch`) |
| `pipe_reg.vhd` | registru pipeline generic (enable pentru stall, flush); 4 instanțe: IF/ID, ID/EX, EX/MEM, MEM/WB |
| `forwarding_unit.vhd`, `operand_mux.vhd` | forwarding |
| `hazard_detection_unit.vhd` | stall load-use |
| `branch_adder.vhd`, `branch_predictor.vhd`, `branch_control.vhd` | salturi |
| `cycle_counter.vhd` | contor de cicli pentru evaluarea performanței |
| `MPG.vhd`, `SSD.vhd` | debouncer pentru butoane și afișaj cu 4 cifre |
| `basys3.xdc` | constrângeri pentru pinii plăcii |
| `tb_*.vhd` | testbench-uri (vezi mai jos) |

## Build în Vivado

1. Proiect RTL nou, cip `xc7a35tcpg236-1` (Basys 3).
2. Adaugă fișierele `.vhd` (fără `tb_*`) la *Design Sources* și `basys3.xdc` la *Constraints*.
3. Setează `test_env` ca *top*.
4. *Generate Bitstream*, apoi *Program Device*.

## Folosire pe placă

| Control | Funcție |
|---|---|
| `btn[0]` (centru) | un ciclu de ceas |
| `btn[1]` (sus) | reset (PC, registre pipeline, BHT, contor) |
| `sw[7:5]` | ce se afișează: `000` instrucțiunea, `001` PC+4, `010` RD1, `011` RD2, `100` imediatul extins, `101` rezultatul ALU, `110` date din memorie, `111` valoarea scrisă în registru |
| `sw[8]` | jumătatea de jos (0) sau de sus (1) a valorii de 32 de biți |
| `sw[14]` | afișează numărul de cicli măsurat |
| `sw[15]` | predicție: 0 statică, 1 dinamică |

## Testare

Fiecare componentă nouă are testbench propriu, cu verificări `assert`:

`tb_forwarding_unit`, `tb_operand_mux`, `tb_hazard_detection_unit`, `tb_pipe_reg`, `tb_branch_adder`, `tb_branch_predictor`, `tb_branch_control`, `tb_cycle_counter`.

`tb_mips` testează procesorul întreg: acționează butoanele, citește afișajul ca pe placă și verifică rezultatul programului în ambele moduri de predicție. **Necesită în `IFetch` programul fără NOP-uri** (programul „elemente impare” de mai jos).

Rulare: click dreapta pe testbench → *Set as Top* → *Run Behavioral Simulation*. Pentru `tb_mips`, apoi `run all` în *Tcl Console*. Mesajul final este `Test ... terminat`, fără mesaje `gresit`.

## Programe de test

| Program | Ce verifică | Rezultat |
|---|---|---|
| Numărarea elementelor impare dintr-un vector | forwarding, load-use, `beq`, `j` | 4 |
| `lw` urmat de `add` dependent | stall load-use | 14 |
| Buclă cu `bgez`, 11 iterații | predicția dinamică, flush | registrul ajunge la -1 |

Memoria de instrucțiuni se schimbă în `IFetch.vhd`, la `signal rom`.

## Performanță

Cicli până când primul `sw` ajunge în MEM (`cycle_counter`). „Cu NOP-uri” este procesorul fără mecanismele hardware, cu NOP-uri puse în program.

| Program | Cu NOP-uri | Predicție statică | Predicție dinamică |
|---|---|---|---|
| Elemente impare | 114 | 63 | 63 |
| Buclă | 83 | 46 | 39 |
| Accelerare, elemente impare | 1 | 1,81 | 1,81 |
| Accelerare, buclă | 1 | 1,80 | 2,13 |

Accelerarea este raportul dintre ciclii variantei cu NOP-uri și ciclii variantei măsurate. Valorile provin din simulare. Predicția dinamică aduce câștig doar pe bucle cu salturi luate repetat.

## Limitări

- BHT cu 16 intrări, fără BTB: adresa țintă se calculează în ID.
- Rezolvarea saltului se face în EX, deci o predicție greșită costă 2 cicli.
- Testarea pe placă nu face parte din această versiune a documentației.
