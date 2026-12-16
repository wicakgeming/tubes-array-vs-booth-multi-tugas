// =============================================================================
// Testbench   : tb_booth_mult_core
// Description : Self-Checking Testbench (Pure Verilog-2001) untuk booth_mult_core
//               Menguji:
//               - Phase 0 : Verifikasi Reset (Async Active-Low rst_n)
//               - Phase 1 : Operasi Dasar & Edge Cases (Direkam ke waveform.vcd)
//               - Phase 2 : Protocol Handshake (start ditahan tinggi di DONE) &
//                           Mid-Operation Reset
//               - Phase 3 : Exhaustive Sweep 256 x 256 = 65.536 kombinasi signed
// Standard    : IEEE 1364-2001 (Verilog-2001)
// Author      : Dimas Putro Wicaksono
// NIM         : 101032580004
// =============================================================================

`timescale 1ns/1ps

module tb_booth_mult_core;

    // -------------------------------------------------------------------------
    // Sinyal Stimulus & Respons DUT
    // -------------------------------------------------------------------------
    reg                clk;
    reg                rst_n;
    reg                start;
    reg  signed [7:0]  a_in;
    reg  signed [7:0]  b_in;

    wire signed [15:0] product_out;
    wire               done;
    wire        [3:0]  cycle_cnt;

    // -------------------------------------------------------------------------
    // Instansiasi DUT (booth_mult_core)
    // -------------------------------------------------------------------------
    booth_mult_core dut (
        .clk         (clk),
        .rst_n       (rst_n),
        .start       (start),
        .a_in        (a_in),
        .b_in        (b_in),
        .product_out (product_out),
        .done        (done),
        .cycle_cnt   (cycle_cnt)
    );

    // -------------------------------------------------------------------------
    // Pembangkit Clock 50 MHz (Periode 20 ns, konsisten dengan SDC & LibreLane)
    // -------------------------------------------------------------------------
    initial clk = 1'b0;
    always #10 clk = ~clk;

    // -------------------------------------------------------------------------
    // Penghitung Statistik Verifikasi
    // -------------------------------------------------------------------------
    integer directed_tests;
    integer directed_err;
    integer protocol_tests;
    integer protocol_err;
    integer exhaustive_tests;
    integer prod_err;
    integer cyc_err;
    integer a_int;
    integer b_int;

    // -------------------------------------------------------------------------
    // Task: Menjalankan 1 Transaksi Perkalian & Memeriksa Hasil Otomatis
    // -------------------------------------------------------------------------
    task run_single_case;
        input signed [7:0] a_val;
        input signed [7:0] b_val;
        input              verbose;
        input              is_directed;

        reg signed [15:0] expected;
        reg signed [15:0] cap_prod;
        reg        [3:0]  cap_cyc;
        integer           timeout;
        reg               done_seen;
        reg               case_ok;
    begin
        expected  = a_val * b_val;
        done_seen = 1'b0;
        cap_prod  = 16'sd0;
        cap_cyc   = 4'd0;

        // Pastikan berada di IDLE sebelum memberi pulsa start
        @(negedge clk);
        a_in  = a_val;
        b_in  = b_val;
        start = 1'b1;

        // Tahan start 1 siklus clock agar FSM masuk IDLE -> LOAD
        @(negedge clk);
        start = 1'b0;

        // Tunggu sampai sinyal done aktif (dengan batas timeout pengaman)
        timeout = 0;
        while (!done_seen && (timeout < 20)) begin
            @(posedge clk);
            #1;
            if (done === 1'b1) begin
                cap_prod  = product_out;
                cap_cyc   = cycle_cnt;
                done_seen = 1'b1;
            end
            timeout = timeout + 1;
        end

        // Beri 1 siklus lagi agar FSM kembali ke IDLE (DONE -> IDLE)
        @(posedge clk);
        #1;

        case_ok = 1'b1;

        if (!done_seen || (cap_prod !== expected)) begin
            case_ok = 1'b0;
            if (is_directed) begin
                directed_err = directed_err + 1;
            end else begin
                prod_err = prod_err + 1;
            end
            if (prod_err <= 10 || is_directed) begin
                $display("  [FAIL][PROD] A=%0d, B=%0d | got=%0d (0x%04h), exp=%0d (0x%04h), done=%0b",
                         a_val, b_val, cap_prod, cap_prod, expected, expected, done_seen);
            end
        end

        if (!done_seen || (cap_cyc !== 4'd4)) begin
            case_ok = 1'b0;
            if (is_directed) begin
                directed_err = directed_err + 1;
            end else begin
                cyc_err = cyc_err + 1;
            end
            if (cyc_err <= 5 || is_directed) begin
                $display("  [FAIL][CYC ] A=%0d, B=%0d | cyc=%0d, exp=4",
                         a_val, b_val, cap_cyc);
            end
        end

        if (is_directed) begin
            directed_tests = directed_tests + 1;
        end else begin
            exhaustive_tests = exhaustive_tests + 1;
        end

        if (verbose) begin
            $display("  A=%4d | B=%4d | Exp=%6d (0x%04h) | Got=%6d (0x%04h) | Cyc=%0d | %s",
                     a_val, b_val, expected, expected, cap_prod, cap_prod, cap_cyc,
                     case_ok ? "PASS" : "FAIL");
        end
    end
    endtask

    // -------------------------------------------------------------------------
    // Task: Uji Hold-in-DONE (start tetap 1 saat selesai)
    // -------------------------------------------------------------------------
    task test_hold_done_protocol;
        reg signed [15:0] expected;
        integer           timeout;
        reg               ok;
    begin
        expected = 8'sd25 * (-8'sd13);
        ok       = 1'b1;

        @(negedge clk);
        a_in  = 8'sd25;
        b_in  = -8'sd13;
        start = 1'b1;

        // Biarkan start tetap 1 hingga done muncul
        timeout = 0;
        while ((done !== 1'b1) && (timeout < 20)) begin
            @(posedge clk);
            #1;
            timeout = timeout + 1;
        end

        if (done !== 1'b1 || product_out !== expected || cycle_cnt !== 4'd4) begin
            ok = 1'b0;
        end

        // Tahan start = 1 selama 2 siklus tambahan, done & output harus tetap bertahan
        repeat (2) begin
            @(posedge clk);
            #1;
            if (done !== 1'b1 || product_out !== expected) begin
                ok = 1'b0;
            end
        end

        // Turunkan start = 0, pada siklus berikutnya done harus kembali 0 (IDLE)
        @(negedge clk);
        start = 1'b0;
        @(posedge clk);
        #1;
        if (done !== 1'b0) begin
            ok = 1'b0;
        end

        protocol_tests = protocol_tests + 1;
        if (!ok) begin
            protocol_err = protocol_err + 1;
            $display("  [FAIL] Hold-in-DONE protocol check");
        end else begin
            $display("  [PASS] Hold-in-DONE protocol check (done held while start=1, released when start=0)");
        end
    end
    endtask

    // -------------------------------------------------------------------------
    // Task: Uji Mid-Operation Asynchronous Reset
    // -------------------------------------------------------------------------
    task test_mid_calc_reset;
        reg ok;
    begin
        ok = 1'b1;

        @(negedge clk);
        a_in  = -8'sd100;
        b_in  =  8'sd50;
        start = 1'b1;

        @(negedge clk);
        start = 1'b0;

        // Tunggu 2 siklus agar masuk ke tengah state CALC
        repeat (2) @(posedge clk);
        #3;

        // Berikan reset asinkron di tengah komputasi
        rst_n = 1'b0;
        #2;
        if (product_out !== 16'sd0 || done !== 1'b0 || cycle_cnt !== 4'd0) begin
            ok = 1'b0;
        end

        // Lepaskan reset dan pastikan DUT kembali beroperasi normal
        @(negedge clk);
        rst_n = 1'b1;
        @(posedge clk);
        #1;

        protocol_tests = protocol_tests + 1;
        if (!ok) begin
            protocol_err = protocol_err + 1;
            $display("  [FAIL] Mid-CALC async reset check");
        end else begin
            $display("  [PASS] Mid-CALC async reset check (registers cleared immediately)");
        end
    end
    endtask

    // -------------------------------------------------------------------------
    // Skenario Utama Testbench
    // -------------------------------------------------------------------------
    initial begin
        $dumpfile("tb/waveform.vcd");
        $dumpvars(0, tb_booth_mult_core);

        directed_tests   = 0;
        directed_err     = 0;
        protocol_tests   = 0;
        protocol_err     = 0;
        exhaustive_tests = 0;
        prod_err         = 0;
        cyc_err          = 0;

        rst_n = 1'b0;
        start = 1'b0;
        a_in  = 8'sd0;
        b_in  = 8'sd0;

        $display("============================================================================");
        $display(" SELF-CHECKING TESTBENCH : booth_mult_core (8-Bit Signed Radix-4 Booth)");
        $display(" Standard                : Verilog-2001 (IEEE 1364-2001)");
        $display(" Author                  : Dimas Putro Wicaksono - 101032580004");
        $display("============================================================================");

        // Phase 0: Verifikasi kondisi reset awal
        repeat (2) @(posedge clk);
        #1;
        protocol_tests = protocol_tests + 1;
        if (product_out !== 16'sd0 || done !== 1'b0 || cycle_cnt !== 4'd0) begin
            protocol_err = protocol_err + 1;
            $display("[PHASE 0] Initial Reset Check : FAIL");
        end else begin
            $display("[PHASE 0] Initial Reset Check : PASS (product_out=0, done=0, cycle_cnt=0)");
        end

        @(negedge clk);
        rst_n = 1'b1;
        @(posedge clk);

        // Phase 1: Operasi Dasar & Kondisi Batas (Edge Cases) -> Direkam ke VCD
        $display("----------------------------------------------------------------------------");
        $display("[PHASE 1] Directed Basic Operations & Edge Cases (Recorded to waveform.vcd)");
        run_single_case( 8'sd0,     8'sd0,    1'b1, 1'b1);  // Zero x Zero
        run_single_case( 8'sd0,     8'sd127,  1'b1, 1'b1);  // Zero x Max Positive
        run_single_case(-8'sd128,   8'sd0,    1'b1, 1'b1);  // Min Negative x Zero
        run_single_case( 8'sd1,     8'sd1,    1'b1, 1'b1);  // Unit Positive
        run_single_case(-8'sd1,    -8'sd1,    1'b1, 1'b1);  // Unit Negative
        run_single_case( 8'sd15,    8'sd10,   1'b1, 1'b1);  // Pos x Pos
        run_single_case( 8'sd15,   -8'sd10,   1'b1, 1'b1);  // Pos x Neg
        run_single_case(-8'sd42,    8'sd37,   1'b1, 1'b1);  // Neg x Pos
        run_single_case(-8'sd25,   -8'sd13,   1'b1, 1'b1);  // Neg x Neg
        run_single_case( 8'sd127,   8'sd127,  1'b1, 1'b1);  // Edge: Max x Max (+16129)
        run_single_case(-8'sd128,   8'sd127,  1'b1, 1'b1);  // Edge: Min x Max (-16256)
        run_single_case( 8'sd127,  -8'sd128,  1'b1, 1'b1);  // Edge: Max x Min (-16256)
        run_single_case(-8'sd128,  -8'sd128,  1'b1, 1'b1);  // Edge: Min x Min (+16384)
        run_single_case(-8'sd128,  -8'sd1,    1'b1, 1'b1);  // Edge: Min x -1  (+128)
        run_single_case( 8'sd127,  -8'sd1,    1'b1, 1'b1);  // Edge: Max x -1  (-127)

        // Phase 2: Protocol & Mid-Operation Reset Tests (juga terekam di VCD)
        $display("----------------------------------------------------------------------------");
        $display("[PHASE 2] FSM Protocol & Mid-Operation Async Reset Tests");
        test_hold_done_protocol;
        test_mid_calc_reset;
        run_single_case(-8'sd64, 8'sd32, 1'b1, 1'b1);       // Recovery check after reset

        // Hentikan dump VCD sebelum exhaustive sweep agar file VCD ringkas & mudah dibuka
        $dumpoff;

        // Phase 3: Exhaustive Sweep 256 x 256 = 65.536 kombinasi 8-bit signed
        $display("----------------------------------------------------------------------------");
        $display("[PHASE 3] Exhaustive Sweep: 256 x 256 = 65,536 Signed Combinations");
        for (a_int = -128; a_int <= 127; a_int = a_int + 1) begin
            for (b_int = -128; b_int <= 127; b_int = b_int + 1) begin
                run_single_case(a_int[7:0], b_int[7:0], 1'b0, 1'b0);
            end
        end

        // Ringkasan Akhir
        $display("============================================================================");
        $display(" VERIFICATION SUMMARY (booth_mult_core)");
        $display("   Directed & Edge Cases : %0d tested, %0d errors -> %s",
                 directed_tests, directed_err, (directed_err == 0) ? "PASS" : "FAIL");
        $display("   Protocol & Reset      : %0d tested, %0d errors -> %s",
                 protocol_tests, protocol_err, (protocol_err == 0) ? "PASS" : "FAIL");
        $display("   Exhaustive Sweep      : %0d tested, prod_err=%0d, cyc_err=%0d -> %s",
                 exhaustive_tests, prod_err, cyc_err,
                 (exhaustive_tests == 65536 && prod_err == 0 && cyc_err == 0) ? "PASS" : "FAIL");
        $display("----------------------------------------------------------------------------");

        if (directed_err == 0 && protocol_err == 0 &&
            exhaustive_tests == 65536 && prod_err == 0 && cyc_err == 0) begin
            $display(" OVERALL TESTBENCH STATUS : PASS (100%% VERIFIED)");
        end else begin
            $display(" OVERALL TESTBENCH STATUS : FAIL");
        end
        $display("============================================================================");

        $finish;
    end

endmodule
