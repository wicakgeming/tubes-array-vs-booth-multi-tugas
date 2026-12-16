# Panduan Pengambilan Screenshot & Finalisasi Laporan PDF

Setiap screenshot yang dimasukkan ke laporan **WAJIB menampilkan Nama Lengkap (dan NIM) Anda** agar terbukti merupakan hasil eksekusi pribadi dan bebas kecurangan.

---

## Langkah Persiapan (Lakukan 1 Kali di Awal — ~2 Menit)

Ganti placeholder `[NAMA LENGKAP]`, `[NIM]`, dan `[KELAS]` pada 3 berkas berikut (cukup pakai VS Code / Notepad):
1. `rtl/booth_mult_core.v` → baris 8–10 (komentar header)
2. `tb/tb_booth_mult_core.v` → baris 12–14 dan baris 240 (`$display(" Author : ...")`)
3. `tb/run_sim.do` → baris 14 (`set STUDENT_ID "Nama Lengkap - NIM"`)

---

## Daftar 7 Screenshot Wajib & Cara Mengambilnya

Simpan semua file gambar di folder `docs/screenshots/` sesuai nama file berikut agar rapi:

### Screenshot 1 — Kode Modul RTL Verilog-2001 (`01_rtl_code.png`)
- **Apa yang ditampilkan:** File `rtl/booth_mult_core.v` dibuka di VS Code / editor kode yang memperlihatkan header komentar berisi **Nama Lengkap & NIM**, deklarasi port `clk`, `rst_n`, `start`, `a_in`, `b_in`, `product_out`, `done`, `cycle_cnt`, dan logika FSM/Booth.
- **Cara menampilkan nama:** Sudah terlihat langsung di bagian komentar header (`Author: ...`, `NIM: ...`) di baris paling atas kode.

---

### Screenshot 2 — Simulasi ModelSim: Waveform (`02_modelsim_waveform.png`)
- **Langkah di Laptop Anda:**
  1. Buka **ModelSim - Intel FPGA Starter Edition**.
  2. Klik **File → Change Directory...** → pilih folder:
     `z:\Dimas FIle\Sekolah\semester 3\apsis\tubes-array-vs-booth-multi-tugas`
  3. Pada jendela **Transcript** di bawah, ketik lalu Enter:
     ```tcl
     do tb/run_sim.do
     ```
  4. Jendela **Wave** akan otomatis terbuka menampilkan sinyal-sinyal dengan radix rapi dan sudah di-zoom pada rentang `0 ns – 2600 ns` (terlihat reset awal, operasi dasar, *edge cases* `-128 × -128 = 16384`, `-128 × 127 = -16256`, `127 × 127 = 16129`, dan *mid-CALC reset*).
  5. *(Opsional)* Zoom lebih dekat pada salah satu transaksi (misal `-128 × -128`) agar transisi `state` `0 -> 1 -> 2 (4 siklus) -> 3 -> 0` dan `cycle_cnt = 4` tampak sangat jelas.
- **Cara menampilkan nama:** Baris paling atas di jendela Wave otomatis menampilkan divider kuning/biru `=== Verifikasi: Nama Lengkap - NIM ===` dari `tb/run_sim.do`.

---

### Screenshot 3 — Simulasi ModelSim: Transcript Log PASS (`03_modelsim_transcript_pass.png`)
- **Langkah di Laptop Anda (lanjutan dari Screenshot 2):**
  1. Masih di ModelSim yang sama, ketik di jendela **Transcript** lalu Enter:
     ```tcl
     run -all
     ```
  2. Jika muncul pop-up *"Are you sure you want to finish?"* (karena perintah `$finish`), klik **No** (supaya ModelSim tidak langsung tertutup).
  3. Perbesar jendela **Transcript** agar terlihat mulai dari header `Author : Nama Lengkap - NIM`, daftar `[PHASE 1]` (semua `PASS`), `[PHASE 2]` (`PASS`), hingga bagian akhir `Exhaustive Sweep : 65536 tested, prod_err=0, cyc_err=0 -> PASS` dan `OVERALL TESTBENCH STATUS : PASS (100% VERIFIED)`.
- **Cara menampilkan nama:** Sudah otomatis tercetak di baris `Author : ...` pada Transcript. *(Anda juga bisa ketik `echo "Diverifikasi oleh: Nama Lengkap - NIM"` tepat sebelum screenshot.)*

---

### Screenshot 4 — Intel Quartus Prime: Compilation Summary & Resource (`04_quartus_resource.png`)
- **Langkah di Laptop Anda:**
  1. Buka **Intel Quartus Prime 25.1 Lite**.
  2. Klik **File → Open Project...** → buka:
     `z:\Dimas FIle\Sekolah\semester 3\apsis\tubes-array-vs-booth-multi-tugas\fpga\booth_mult_core.qpf`
  3. Buka file `rtl/booth_mult_core.v` di tab editor (agar header **Nama & NIM** terlihat) — atau jalankan **Processing → Start Compilation** (Ctrl+L) jika ingin memperbarui *timestamp* kompilasi.
  4. Buka **Compilation Report → Flow Summary** dan/atau **Fitter → Resource Section → Resource Usage Summary** (memperlihatkan `Logic utilization (in ALMs): 55 / 41,910 (< 1 %)`, `Combinational ALUTs: 83`, `Total registers: 55`, `Total DSP Blocks: 0`).
- **Cara menampilkan nama:** Split/undock tab `booth_mult_core.v` di samping laporan, ATAU letakkan jendela kecil Notepad/Sticky Note bertuliskan **Nama Lengkap - NIM** di sudut layar Quartus (tanpa menutupi tabel angka!).

---

### Screenshot 5 — Intel Quartus Prime: Timing Analyzer Fmax & Slack (`05_quartus_sta_fmax.png`)
- **Langkah di Laptop Anda (lanjutan dari Quartus):**
  1. Pada **Compilation Report**, perluas **Timing Analyzer → Slow 1100mV 85C Model → Fmax Summary** (menampilkan **`203.58 MHz`** untuk clock `clk`).
  2. Bisa juga ambil 1 screenshot tambahan atau tampilkan panel **Setup Summary** (`Slack: 15.088 ns`, `TNS: 0.000 ns`) dan **Hold Summary** (`Slack: 0.220 ns`, `TNS: 0.000 ns`).
  3. *(Opsional)* Buka **Tools → Timing Analyzer** untuk tampilan *interactive STA summary*.
- **Cara menampilkan nama:** Sama seperti Screenshot 4 (tampilkan tab komentar nama di `booth_mult_core.v` atau Sticky Note **Nama Lengkap - NIM** di pojok window).

---

### Screenshot 6 — WSL Terminal LibreLane: DRC/LVS/Antenna Passed & STA (`06_librelane_drc_lvs_sta.png`)
- **Langkah di Laptop Anda:**
  1. Buka terminal **WSL (Ubuntu)**.
  2. Jalankan perintah berikut (ganti `NAMA LENGKAP` dan `NIM` dengan data Anda):
     ```bash
     clear
     echo "============================================================"
     echo " Mahasiswa : NAMA LENGKAP | NIM : NIM_ANDA"
     echo " Modul RTL : booth_mult_core.v (Verilog-2001, Sky130A 20 ns)"
     echo "============================================================"
     cat ~/booth_mult_core_asic/asic/runs/booth_v2001_run/76-misc-reportmanufacturability/manufacturability.rpt
     echo ""
     cat ~/booth_mult_core_asic/asic/runs/booth_v2001_run/55-openroad-stapostpnr/summary.rpt
     ```
  3. *(Jika ingin menjalankan ulang LibreLane langsung di terminal untuk screenshot proses run)*:
     ```bash
     cd ~/booth_mult_core_asic
     source ~/librelane-env/bin/activate
     librelane --dockerized --run-tag booth_v2001_run asic/config.json
     ```
  4. Ambil screenshot terminal yang menampilkan baris identitas Anda + `Antenna / LVS / DRC Passed ✅` + tabel `STA Summary` (`Hold Vio = 0`, `Setup Vio = 0`).

---

### Screenshot 7 — KLayout: Tata Letak Akhir GDSII (`07_klayout_gds.png`)
- **Langkah di Laptop Anda:**
  1. Di terminal **WSL (Ubuntu)**, jalankan:
     ```bash
     klayout ~/booth_mult_core_asic/asic/runs/booth_v2001_run/final/gds/booth_mult_core.gds &
     ```
  2. Setelah jendela **KLayout** terbuka:
     - Tekan tombol **`*`** (tanda bintang) atau menu **Display → Full Hierarchy** agar seluruh *standard cells* & *metal routing* terlihat penuh (bukan sekadar kotak kosong).
     - Tekan **`F2`** (*Zoom Fit*) agar seluruh chip `booth_mult_core` pas di tengah layar.
  3. **Cara menampilkan nama di dalam KLayout:**
     - **Opsi A (Paling Rapi):** Posisikan jendela **KLayout** berdampingan atau sedikit di atas terminal WSL yang masih menampilkan banner `Mahasiswa : NAMA LENGKAP | NIM : NIM_ANDA`, lalu screenshot keseluruhan layar.
     - **Opsi B (Teks di Canvas KLayout):** Klik toolbar **Ruler** (`R`) di KLayout → tarik garis kecil di pinggir atas layout → double-click ruler → ganti label teksnya menjadi `Nama Lengkap - NIM` (hanya anotasi visual, tidak mengubah file `.gds`).
  4. Ambil screenshot dan simpan sebagai `docs/screenshots/07_klayout_gds.png`.

---

## Langkah Akhir: Mengisi Laporan & Ekspor PDF (5 Menit)

1. Buka file **`docs/Laporan_Tugas_booth_mult_core.docx`** menggunakan **Microsoft Word**.
2. Tekan **Ctrl+H** (*Find & Replace*) untuk mengganti placeholder identitas:
   - `[NAMA LENGKAP]` → Nama Lengkap Anda
   - `[NIM]` → NIM Anda
   - `[KELAS]` → Kelas Anda (mis. `TK-48-01`)
   - `[NAMA DOSEN]` → Nama Dosen Pengampu
3. Cari setiap kotak abu-abu bertuliskan **`[TEMPEL SCREENSHOT #1 ...]`** sampai **`[TEMPEL SCREENSHOT #7 ...]`**, hapus kotak teks placeholder-nya, lalu masukkan gambar screenshot Anda (**Insert → Pictures**).
4. Simpan file Word (`Ctrl+S`), lalu ekspor ke PDF:
   **File → Save As → Save as type: PDF** → timpa file **`docs/Laporan_Tugas_booth_mult_core.pdf`**.
5. Push perubahan final (nama di kode + screenshot + laporan PDF final) ke GitHub:
   ```powershell
   cd "z:\Dimas FIle\Sekolah\semester 3\apsis\tubes-array-vs-booth-multi-tugas"
   git add .
   git commit -m "docs: add personal identity, screenshots, and final PDF report"
   git push origin main
   ```
