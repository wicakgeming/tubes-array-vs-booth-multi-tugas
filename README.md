# Implementasi RTL-to-GDSII Subsistem `booth_mult_core` (8-Bit Signed Radix-4 Booth Multiplier)

Repository ini berisi implementasi lengkap satu subsistem fungsional dari Tugas Besar **ACK3DAB3 — Aplikasi Sistem Digital** (*Perbandingan Array Multiplier vs. Radix-4 Booth Multiplier*), yaitu **`booth_mult_core`** dengan tahapan:

1. **Penyusunan Modul RTL (`rtl/booth_mult_core.v`)**, sinyal standar `clk` & `rst_n`.
2. **Verifikasi Fungsional (`tb/tb_booth_mult_core.v`)** — *Self-checking testbench* mencakup uji reset, 15 kasus dasar & *edge cases*, uji protokol FSM & *mid-operation reset*, serta *exhaustive sweep* seluruh $256 \times 256 = 65.536$ kombinasi 8-bit *signed*.
3. **Sintesis & Timing FPGA (Intel Quartus Prime 25.1 Lite)** — Target **Cyclone V `5CSEMA6F31C6`**, *clock constraint* `20,000 ns` (`50 MHz`).
4. **Aliran Fisik RTL-to-GDSII (LibreLane v3.0.17 / PDK `sky130A`)** — Memakai berkas RTL yang sama (`rtl/booth_mult_core.v`) hingga menghasilkan tata letak akhir `asic/final/gds/booth_mult_core.gds` **DRC, LVS, Antenna, dan Timing (Setup/Hold)**.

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
| **ASIC (Sky130) — Physical Verification** | **Magic DRC: 0**  · **KLayout DRC: 0**  · **Netgen LVS: 0**  · **Antenna: 0**  |

---

## Struktur Repository

```text
tubes-array-vs-booth-multi-tugas/
├── rtl/
│   └── booth_mult_core.v                  # Modul RTL 
├── tb/
│   ├── tb_booth_mult_core.v               # Self-checking testbench Verilog
│   ├── run_sim.do                         # Script simulasi GUI ModelSim
│   ├── sim_log.txt                        # Log lengkap simulasi ModelSim
│   └── waveform.vcd                       # Rekaman gelombang simulasi Phase 0-2
├── fpga/
│   ├── booth_mult_core.qpf                # Project Intel Quartus Prime 25.1
│   ├── booth_mult_core.qsf                # Pengaturan Cyclone V 5CSEMA6F31C6
│   ├── booth_mult_core.sdc                # Timing constraint 20 ns (50 MHz)
│   └── reports/                           # Laporan kompilasi, Fitter summary, dan STA (.rpt/.summary)
├── asic/
│   ├── config.json                        # Konfigurasi LibreLane
│   ├── final/
│   │   ├── gds/booth_mult_core.gds        # Berkas tata letak akhir GDSII
│   │   ├── klayout_gds/                   # GDSII streamout KLayout
│   │   ├── def/, lef/, lib/, sdc/, sdf/   # View fisik, timing library, & delay signoff (9 PVT corners)
│   │   ├── spef/, spice/, mag/, odb/      # Ekstraksi parasitik RC, SPICE LVS, Magic, & OpenDB
│   │   ├── nl/, pnl/, vh/, json_h/        # Gate-level netlist & powered netlist pasca-PnR
│   │   ├── render/booth_mult_core.png     # Render gambar tata letak GDSII
│   │   └── metrics.json & metrics.csv     # Seluruh metrik signoff LibreLane
│   └── reports/                           # Laporan DRC (Magic & KLayout), LVS, STA, Power, IR Drop, & Yosys
└── docs/
    └── Laporan_Tugas_booth_mult_core.pdf  # Laporan
```
