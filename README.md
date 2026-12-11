# VLSI Minor Project 02: Arithmetic Logic Unit (ALU) with Testbench

> ### ⭐⭐⭐ START HERE — For Evaluator: How to Check the Live Demo in 30 Seconds ⭐⭐⭐
>
> **No software needed. No Verilog simulator needed. Just a web browser.**
>
> 1. **Open this folder on GitHub:** `sim/`
> 2. **Click `simulation.html`** → click **Download** (or double-click the file after downloading).
> 3. **The file opens directly in Chrome / Edge / Firefox.** You will see input boxes for Operand A and Operand B, an operation dropdown, and Zero / Carry / Overflow flags.
> 4. **Type these examples and check the result:**
>    - A = `FF`, B = `01`, Operation = **ADD** → Result = `00`, **Carry = 1, Zero = 1**
>    - A = `7F`, B = `01`, Operation = **ADD** → Result = `80`, **Overflow = 1**
>    - A = `F0`, B = `0F`, Operation = **OR** → Result = `FF`
>    - A = `3C`, B = `00`, Operation = **NOT** → Result = `C3`
> 5. **Click the green `Run EDA Tests` button** — all 11 test cases should show **PASS**.
>
> That's it — the live demo runs 100% offline inside the single HTML file. The Verilog code itself is in `rtl/alu.v` and the testbench is in `tb/alu_tb.v` if you want to re-run it in EDA Playground.

**Student Name:** [Your Name]  
**Roll Number:** [Your Roll Number]  
**College/Institution:** [Your College Name]  
**Academic Session:** 2025–2026  
**Subject:** VLSI Design  
**Brief Provided By:** UNLOX Company (Minor Project 02, VLSI — July)

---

## 📌 Project Overview
This repository contains the complete design, testbench, simulation proofs, and final submission report for **Minor Project 2: ALU with Testbench**. 

The project implements an **8-bit Arithmetic Logic Unit (ALU)** supporting 8 core operations (arithmetic, logical, and shift) with full status flag generation (Zero, Carry, Overflow), verified through both **EDA Playground** and local **Icarus Verilog** simulation.

---

## 📁 Repository Structure

```text
ALU_VLSI_Minor_Project_2/
├── rtl/
│   └── alu.v                     # 8-bit ALU Verilog Design (Combinational Datapath)
├── tb/
│   └── alu_tb.v                  # Comprehensive Testbench (32 Directed + 20 Random Tests)
├── sim/
│   ├── simulation.html           # Interactive Browser-based Live ALU Demo
│   ├── alu_tb.vcd                # Raw VCD Waveform Dump from Icarus Simulation
│   ├── make_waves.ps1            # PowerShell script for waveform generation
│   └── make_waves.ps1.ref        # Reference script
├── wave_alu_clean.png            # Clean high-resolution simulation waveform proof
├── VLSI_Minor_Project_2_Report.docx  # Editable Submission Report (Word)
└── VLSI_Minor_Project_2_Report.pdf   # Print-Ready Submission Report (PDF)
```

---

## ⚙️ ALU Operations & Specifications

| Opcode (`opcode[2:0]`) | Operation | Description | Flags Affected |
| :---: | :---: | :--- | :--- |
| `3'b000` | **ADD** | `Result = A + B` (unsigned & signed) | Zero, Carry, Overflow |
| `3'b001` | **SUB** | `Result = A - B` (borrow in temp[8]) | Zero, Carry (borrow), Overflow |
| `3'b010` | **AND** | Bitwise `A & B` | Zero only |
| `3'b011` | **OR** | Bitwise `A \| B` | Zero only |
| `3'b100` | **XOR** | Bitwise `A ^ B` | Zero only |
| `3'b101` | **SHL** | Logical Shift Left `A << B[2:0]` | Zero only |
| `3'b110` | **SHR** | Logical Shift Right `A >> B[2:0]` | Zero only |
| `3'b111` | **NOT** | Unary Invert `~A` (`B` ignored) | Zero only |

---

## 📊 Simulation Waveform Proof

The waveform below was generated directly from the simulator's Value Change Dump (`alu_tb.vcd`) during Icarus Verilog simulation (`220 ns` total simulation time across 11 key operational test vectors):

![ALU Simulation Waveform](wave_alu_clean.png)

### Key Test Vectors Verified:
1. **`00 + 00` (ADD):** Result `00`, Zero = `1`, Carry = `0`, Overflow = `0`
2. **`05 + 03` (ADD):** Result `08`, Zero = `0`
3. **`7F + 01` (ADD):** Result `80`, Overflow = `1` (Signed positive overflow: `127 + 1 = -128`)
4. **`FF + 01` (ADD):** Result `00`, Carry = `1`, Zero = `1` (Unsigned carry-out wrap-around)
5. **`0A - 03` (SUB):** Result `07`
6. **`F0 & AA` (AND):** Result `A0`
7. **`F0 \| 0F` (OR):** Result `FF`
8. **`FF ^ 0F` (XOR):** Result `F0`
9. **`03 << 2` (SHL):** Result `0C`
10. **`F0 >> 2` (SHR):** Result `3C`
11. **`~3C` (NOT):** Result `C3`

---

## 🚀 How to Run & Verify

### 1. Interactive Browser Demo (No Simulator Needed)
Open `sim/simulation.html` directly in any web browser (Chrome, Edge, Firefox):
* Type hex operands (`A`, `B`), select opcode, and observe the live result and status flags instantly.
* Click **Run EDA Tests** to verify all 11 test cases automatically in a table.

### 2. EDA Playground Simulation
1. Visit [EDA Playground](https://www.edaplayground.com/).
2. Select **Language:** Verilog, **Compiler:** Icarus Verilog 12.0.
3. Paste contents of `rtl/alu.v` into the **Design** pane.
4. Paste contents of `tb/alu_tb.v` into the **Testbench** pane.
5. Check **Open EPWave after run**, then click **Run**.

### 3. Local Icarus Verilog Simulation
If you have Icarus Verilog (`iverilog`, `vvp`) installed on Windows:
```powershell
cd sim
iverilog -o alu_sim.exe ../rtl/alu.v ../tb/alu_tb.v
vvp alu_sim.exe
```

---

## 📄 Submission Report
The final report is available in two formats in this repository:
* **`VLSI_Minor_Project_2_Report.docx`** (Editable Word document — fill your name, college, and signature on the certificate page)
* **`VLSI_Minor_Project_2_Report.pdf`** (7-page print-ready PDF containing abstract, index, theory, code listings, waveform proof, honest limitations, and references)

---

## 📜 License & Acknowledgments
Developed as part of the VLSI Design Minor Project curriculum. Brief provided by UNLOX Company.
