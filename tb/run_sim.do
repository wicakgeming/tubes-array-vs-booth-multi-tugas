# ==============================================================================
# ModelSim GUI Simulation Script for booth_mult_core (Verilog-2001)
#
# PENTING SEBELUM SCREENSHOT:
#   Ganti nilai STUDENT_ID di bawah dengan Nama Lengkap & NIM Anda agar tampil
#   otomatis di jendela Waveform dan Transcript ModelSim!
#
# Cara pakai di ModelSim GUI:
#   1. File -> Change Directory -> pilih folder:
#      z:/Dimas FIle/Sekolah/semester 3/apsis/tubes-array-vs-booth-multi-tugas
#   2. Di jendela Transcript ketik: do tb/run_sim.do
# ==============================================================================

set STUDENT_ID "Dimas Putro Wicaksono - 101032580004"

if {[file exists work]} {
    vdel -lib work -all
}
vlib work
vmap work work

# Kompilasi ketat standar Verilog-2001 (-vlog01compat)
vlog -vlog01compat rtl/booth_mult_core.v
vlog -vlog01compat tb/tb_booth_mult_core.v

# Mulai simulasi dengan akses sinyal internal untuk tampilan waveform
vsim -voptargs=+acc work.tb_booth_mult_core

# Tambahkan identitas & sinyal ke Waveform Window dengan radix yang rapi
add wave -divider "=== Verifikasi: $STUDENT_ID ==="
add wave -divider "Clock & Reset"
add wave -radix binary   /tb_booth_mult_core/clk
add wave -radix binary   /tb_booth_mult_core/rst_n

add wave -divider "Control & Input Operands (8-bit Signed)"
add wave -radix binary   /tb_booth_mult_core/start
add wave -radix decimal  /tb_booth_mult_core/a_in
add wave -radix decimal  /tb_booth_mult_core/b_in

add wave -divider "FSM & Internal Datapath"
add wave -radix unsigned /tb_booth_mult_core/dut/state
add wave -radix unsigned /tb_booth_mult_core/dut/iter_cnt
add wave -radix binary   /tb_booth_mult_core/dut/booth_bits
add wave -radix hex      /tb_booth_mult_core/dut/acc

add wave -divider "Outputs (16-bit Signed)"
add wave -radix decimal  /tb_booth_mult_core/product_out
add wave -radix hex      /tb_booth_mult_core/product_out
add wave -radix binary   /tb_booth_mult_core/done
add wave -radix unsigned /tb_booth_mult_core/cycle_cnt

# Jalankan 2600 ns pertama agar waveform directed, edge cases, & reset terlihat jelas
run 2600 ns
wave zoom range 0ns 2600ns
echo "=========================================================================="
echo " Waveform Phase 0-2 siap di-screenshot! ($STUDENT_ID)"
echo " Ketik 'run -all' di Transcript untuk menyelesaikan 65.536 exhaustive sweep"
echo " lalu ambil screenshot Transcript yang menampilkan OVERALL STATUS: PASS."
echo "=========================================================================="
