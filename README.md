# Implementasi RTL-to-GDSII Subsistem `booth_mult_core` (8-Bit Signed Radix-4 Booth Multiplier)

Repository ini berisi implementasi lengkap satu subsistem fungsional dari Tugas Besar **ACK3DAB3 — Aplikasi Sistem Digital** (*Perbandingan Array Multiplier vs. Radix-4 Booth Multiplier*), yaitu **`booth_mult_core`** dalam standar **Verilog-2001 (IEEE 1364-2001)** yang 100% *synthesizable* dan portabel, dijalankan secara konsisten melalui seluruh tahapan:

1. **Penyusunan Modul RTL (`rtl/booth_mult_core.v`)** — Verilog-2001 murni, sinyal standar `clk` & `rst_n` (active-low), antarmuka konsisten dengan sistem utama.
2. **Verifikasi Fungsional (`tb/tb_booth_mult_core.v`)** — *Self-checking testbench* Verilog-2001 mencakup uji reset, 15 kasus dasar & *edge cases*, uji protokol FSM & *mid-operation reset*, serta *exhaustive sweep* seluruh $256 \times 256 = 65.536$ kombinasi 8-bit *signed* (**100% PASS**).
3. **Sintesis & Timing FPGA (Intel Quartus Prime 25.1 Lite)** — Target **Cyclone V `5CSEMA6F31C6`**, *clock constraint* `20,000 ns` (`50 MHz`).
4. **Aliran Fisik RTL-to-GDSII (LibreLane v3.0.17 / PDK `sky130A`)** — Memakai berkas RTL yang sama (`rtl/booth_mult_core.v`) hingga menghasilkan tata letak akhir `asic/final/gds/booth_mult_core.gds` yang bersih dari pelanggaran **DRC, LVS, Antenna, dan Timing (Setup/Hold)**.

---

## Ringkasan Hasil Pengukuran

| Tahapan / Metrik | Hasil |
| :--- | :--- |
| **Verifikasi ModelSim (`-vlog01compat`)** | **0 Error, 0 Warning** — 16 Directed/Edge + 3 Protocol/Reset + **65.536 Exhaustive = 100% PASS** |
| **FPGA — Logic Utilization (ALMs)** | **55 / 41.910** (`< 1%`), 83 Combinational ALUTs (+10 route-through) |
| **FPGA — Dedicated Registers** | **55** (DSP = 0, RAM = 0, Pins = 40) |
| **FPGA — $F_{\max}$ (Slow 1100mV 85°C / 0°C)** | **203,58 MHz** / **200,88 MHz** (Setup Slack `+15,088 ns` / `+15,022 ns`, TNS = `0,000 ns`) |
| **ASIC (Sky130) — Die / Core Area** | **12.072,40 $\mu\text{m}^2$** / **8.635,78 $\mu\text{m}^2$** |
| **ASIC (Sky130) — Standard Cells & Power** | **539 cells** (utilisasi `57,79%`), **0,2918 mW** (`nom_tt_025C_1v80` @ 50 MHz) |
| **ASIC (Sky130) — Signoff Timing (9 PVT Corners)** | **0 Setup Violations** (Worst Slack `+10,3888 ns` @ SS 100°C, `+13,9222 ns` @ TT 25°C) & **0 Hold Violations** (`+0,1050 ns`) |
| **ASIC (Sky130) — Physical Verification** | **Magic DRC: 0** ✅ · **KLayout DRC: 0** ✅ · **Netgen LVS: 0** ✅ · **Antenna: 0** ✅ |

---

## Struktur Repository

```text
tubes-array-vs-booth-multi-tugas/
├── rtl/
│   └── booth_mult_core.v                  # Modul RTL murni Verilog-2001 (synthesizable)
├── tb/
│   ├── tb_booth_mult_core.v               # Self-checking testbench Verilog-2001
│   ├── run_sim.do                         # Script simulasi GUI ModelSim
│   ├── sim_log.txt                        # Log lengkap simulasi ModelSim (100% PASS)
│   └── waveform.vcd                       # Rekaman gelombang simulasi Phase 0-2
├── fpga/
│   ├── booth_mult_core.qpf                # Project Intel Quartus Prime 25.1
│   ├── booth_mult_core.qsf                # Pengaturan Cyclone V 5CSEMA6F31C6 (Verilog-2001)
│   ├── booth_mult_core.sdc                # Timing constraint 20 ns (50 MHz)
│   └── reports/                           # Laporan kompilasi, Fitter summary, dan STA (.rpt/.summary)
├── asic/
│   ├── config.json                        # Konfigurasi LibreLane (sky130A, CLOCK_PERIOD = 20.0 ns)
│   ├── final/
│   │   ├── gds/booth_mult_core.gds        # Berkas tata letak akhir GDSII (clean DRC/LVS)
│   │   ├── lef/booth_mult_core.lef        # Abstract LEF
│   │   ├── nl/booth_mult_core.nl.v        # Post-PnR gate-level netlist
│   │   └── metrics.json                   # Seluruh metrik signoff LibreLane
│   └── reports/                           # Laporan DRC, LVS, Manufacturability, STA, Power, & render PNG
└── docs/
    ├── Laporan_Tugas_booth_mult_core.pdf  # Laporan lengkap (PDF)
    ├── Laporan_Tugas_booth_mult_core.docx # Sumber laporan editable (Microsoft Word)
    ├── PANDUAN_SCREENSHOT.md              # Panduan langkah demi langkah pengambilan screenshot
    └── screenshots/                       # Folder penyimpanan screenshot hasil eksekusi
```

---

## Cara Menjalankan Ulang (Reproducibility)

### 1. Simulasi ModelSim (Verilog-2001)
```tcl
# Di ModelSim GUI (File -> Change Directory ke folder repo ini):
do tb/run_sim.do
# Setelah melihat waveform directed/edge cases, jalankan exhaustive sweep:
run -all
```
Atau via CLI PowerShell:
```powershell
vlib work
vlog -vlog01compat rtl/booth_mult_core.v tb/tb_booth_mult_core.v
vsim -c -do "run -all; quit -f" work.tb_booth_mult_core
```

### 2. Kompilasi & STA Intel Quartus Prime
Buka `fpga/booth_mult_core.qpf` di **Quartus Prime 25.1 Lite**, lalu klik **Processing → Start Compilation** (atau CLI: `quartus_sh --flow compile booth_mult_core`).

### 3. Aliran RTL-to-GDSII LibreLane & Viewer KLayout (WSL)
```bash
source ~/librelane-env/bin/activate
librelane --dockerized --run-tag booth_v2001_run asic/config.json
klayout asic/final/gds/booth_mult_core.gds &
```
