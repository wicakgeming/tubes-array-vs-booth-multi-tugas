# Panduan Pengambilan Screenshot & Finalisasi Laporan PDF

**Identitas:** Dimas Putro Wicaksono — `101032580004`  
Setiap screenshot yang dimasukkan ke laporan **WAJIB menampilkan nama `Dimas Putro Wicaksono` (dan NIM `101032580004`)** agar terbukti merupakan hasil eksekusi pribadi dan bebas kecurangan.

> **Penting:** Identitas Anda sudah otomatis diisi di `rtl/booth_mult_core.v`, `tb/tb_booth_mult_core.v`, `tb/run_sim.do`, dan `docs/Laporan_Tugas_booth_mult_core.docx`. Anda tinggal langsung mengambil 8 screenshot di bawah ini!

---

## Daftar 8 Screenshot Wajib & Cara Mengambilnya

Simpan semua file gambar di folder `docs/screenshots/` sesuai nama file berikut:

### Screenshot 1 — Kode Modul RTL Verilog-2001 (`01_rtl_code.png`)
- **Langkah:** Buka `rtl/booth_mult_core.v` di VS Code / editor kode.
- **Nama terlihat di:** Header komentar paling atas (`Author : Dimas Putro Wicaksono`, `NIM : 101032580004`) serta deklarasi port `clk`, `rst_n`, `start`, `a_in`, `b_in`, `product_out`, `done`, `cycle_cnt`.

---

### Screenshot 2 — Simulasi ModelSim: Waveform (`02_modelsim_waveform.png`)
- **Langkah:**
  1. Buka **ModelSim - Intel FPGA Starter Edition**.
  2. Klik **File → Change Directory...** → pilih:
     `z:\Dimas FIle\Sekolah\semester 3\apsis\tubes-array-vs-booth-multi-tugas`
  3. Di jendela **Transcript**, ketik lalu Enter:
     ```tcl
     do tb/run_sim.do
     ```
  4. Jendela **Wave** otomatis terbuka menampilkan rentang `0 ns – 2600 ns` (reset awal, operasi dasar, *edge cases* `-128 × -128 = 16384`, `-128 × 127 = -16256`, `127 × 127 = 16129`, & *mid-CALC reset*).
- **Nama terlihat di:** Divider paling atas jendela Wave otomatis bertuliskan `=== Verifikasi: Dimas Putro Wicaksono - 101032580004 ===`.

---

### Screenshot 3 — Simulasi ModelSim: Transcript Log PASS (`03_modelsim_transcript_pass.png`)
- **Langkah (lanjutan dari Screenshot 2):**
  1. Di jendela **Transcript** ModelSim, ketik lalu Enter:
     ```tcl
     run -all
     ```
  2. Saat muncul pop-up *"Are you sure you want to finish?"*, klik **No**.
  3. Perbesar jendela **Transcript** hingga terlihat baris `Author : Dimas Putro Wicaksono - 101032580004`, daftar `PASS`, hingga `OVERALL TESTBENCH STATUS : PASS (100% VERIFIED)`.
- **Nama terlihat di:** Baris `Author : Dimas Putro Wicaksono - 101032580004` langsung di Transcript.

---

### Screenshot 4 — Intel Quartus Prime: RTL Viewer (`04_quartus_rtl_viewer.png`)
- **Langkah:**
  1. Buka **Intel Quartus Prime 25.1 Lite**.
  2. Klik **File → Open Project...** → buka:
     `z:\Dimas FIle\Sekolah\semester 3\apsis\tubes-array-vs-booth-multi-tugas\fpga\booth_mult_core.qpf`
  3. *(Jika diminta atau ingin re-compile dengan komentar baru)* klik **Processing → Start Compilation** (`Ctrl+L`).
  4. Buka **Tools → Netlist Viewers → RTL Viewer** untuk menampilkan skematik hasil sintesis `booth_mult_core` (blok FSM, register `m_reg`/`acc`/`product_out`, mux Booth, dan penjumlah 10-bit).
- **Nama terlihat di:** Title bar jendela RTL Viewer otomatis menampilkan path folder `Z:/Dimas FIle/.../booth_mult_core`, dan tambahkan jendela kecil Sticky Note / Notepad bertuliskan **`Dimas Putro Wicaksono - 101032580004`** di sudut kosong layar agar makin jelas (jangan gunakan gambar milik orang lain).

---

### Screenshot 5 — Intel Quartus Prime: Flow Summary & Resource (`05_quartus_resource.png`)
- **Langkah (masih di Quartus):**
  1. Buka **Compilation Report → Flow Summary** atau **Fitter → Resource Section → Resource Usage Summary** (memperlihatkan `Logic utilization (in ALMs): 55 / 41,910 (< 1 %)`, `Combinational ALUTs: 83`, `Total registers: 55`, `Total DSP Blocks: 0`).
- **Nama terlihat di:** Buka tab `booth_mult_core.v` berdampingan (split view) atau tampilkan Sticky Note **`Dimas Putro Wicaksono - 101032580004`** di sudut layar.

---

### Screenshot 6 — Intel Quartus Prime: Timing Analyzer Fmax & Slack (`06_quartus_sta_fmax.png`)
- **Langkah (masih di Quartus):**
  1. Pada **Compilation Report**, buka **Timing Analyzer → Slow 1100mV 85C Model → Fmax Summary** (`203.58 MHz`) serta **Setup Summary** (`Slack: 15.088 ns`, `TNS: 0.000 ns`).
- **Nama terlihat di:** Tampilkan tab `booth_mult_core.v` berdampingan atau Sticky Note **`Dimas Putro Wicaksono - 101032580004`** di sudut layar.

---

### Screenshot 7 — WSL Terminal LibreLane: DRC/LVS/Antenna Passed & STA (`07_librelane_drc_lvs_sta.png`)
- **Langkah:** Buka terminal **WSL (Ubuntu)**, lalu copy-paste perintah berikut:
  ```bash
  clear
  echo "================================================================"
  echo " Mahasiswa : Dimas Putro Wicaksono | NIM : 101032580004"
  echo " Modul RTL : booth_mult_core.v (Verilog-2001, Sky130A 20 ns)"
  echo "================================================================"
  cat ~/booth_mult_core_asic/asic/runs/booth_v2001_run/76-misc-reportmanufacturability/manufacturability.rpt
  echo ""
  cat ~/booth_mult_core_asic/asic/runs/booth_v2001_run/55-openroad-stapostpnr/summary.rpt
  ```
- **Nama terlihat di:** Banner paling atas terminal tepat di atas hasil `Antenna / LVS / DRC Passed ✅` dan tabel `STA Summary`.

---

### Screenshot 8 — KLayout: Tata Letak Akhir GDSII (`08_klayout_gds.png`)
- **Langkah:** Di terminal **WSL (Ubuntu)**, jalankan:
  ```bash
  klayout ~/booth_mult_core_asic/asic/runs/booth_v2001_run/final/gds/booth_mult_core.gds &
  ```
  - Tekan **`*`** (atau menu **Display → Full Hierarchy**) agar seluruh *standard cells* & *metal routing* tampil penuh.
  - Tekan **`F2`** (*Zoom Fit*).
- **Nama terlihat di:** Posisikan jendela KLayout berdampingan dengan terminal WSL yang masih menampilkan banner `Dimas Putro Wicaksono | NIM : 101032580004`, ATAU klik toolbar **Ruler (`R`)** di KLayout → tarik garis pendek di pinggir atas → double-click ruler → ganti labelnya menjadi `Dimas Putro Wicaksono - 101032580004`.

---

## Langkah Akhir: Memasukkan Screenshot ke Laporan & Push PDF Final

1. Buka **`docs/Laporan_Tugas_booth_mult_core.docx`** di **Microsoft Word**.
2. *(Opsional)* Isi `[NAMA DOSEN]` di halaman sampul (atau hapus baris Dosen Pengampu jika tidak diperlukan).
3. Ganti kotak kuning **`[TEMPEL SCREENSHOT #1 ...]`** sampai **`[TEMPEL SCREENSHOT #8 ...]`** dengan 8 screenshot Anda (**Insert → Pictures**).
4. Simpan (`Ctrl+S`), lalu ekspor ke PDF: **File → Save As → PDF** menimpa **`docs/Laporan_Tugas_booth_mult_core.pdf`**.
5. Push ke GitHub:
   ```powershell
   cd "z:\Dimas FIle\Sekolah\semester 3\apsis\tubes-array-vs-booth-multi-tugas"
   git add .
   git commit -m "docs: add 8 screenshots and final PDF report"
   git push origin main
   ```
