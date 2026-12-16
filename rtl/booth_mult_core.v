// =============================================================================
// Module      : booth_mult_core
// Description : 8-bit Signed Radix-4 Booth Multiplier (Pure Verilog-2001)
//               Subsistem fungsional dari Tugas Besar ACK3DAB3 (Array vs Booth)
//               Arsitektur FSM 4-state (IDLE -> LOAD -> CALC -> DONE), 4 siklus
//               komputasi (iterasi Radix-4, 2 bit per siklus).
// Standard    : IEEE 1364-2001 (Verilog-2001), 100% Synthesizable & Portable
// Author      : [NAMA LENGKAP]
// NIM         : [NIM]
// Kelas       : [KELAS]
// =============================================================================

module booth_mult_core (
    input  wire               clk,
    input  wire               rst_n,
    input  wire               start,
    input  wire signed [7:0]  a_in,
    input  wire signed [7:0]  b_in,
    output reg  signed [15:0] product_out,
    output reg                done,
    output reg         [3:0]  cycle_cnt
);

    // -------------------------------------------------------------------------
    // Definisi State FSM (Verilog-2001 localparam)
    // -------------------------------------------------------------------------
    localparam [1:0] S_IDLE = 2'b00;
    localparam [1:0] S_LOAD = 2'b01;
    localparam [1:0] S_CALC = 2'b10;
    localparam [1:0] S_DONE = 2'b11;

    reg [1:0] state;
    reg [1:0] next_state;

    // -------------------------------------------------------------------------
    // Register Datapath Sekuensial
    // -------------------------------------------------------------------------
    reg signed [7:0]  m_reg;      // Multiplicand (a_in)
    reg        [16:0] acc;        // Shift register {A[7:0], Q[7:0], Q_-1}
    reg        [1:0]  iter_cnt;   // Pencacah iterasi Radix-4: 0..3 (4 siklus)

    // -------------------------------------------------------------------------
    // Sinyal Kombinasional Radix-4 Booth Recoding & Adder/Subtractor (10-bit)
    // -------------------------------------------------------------------------
    reg signed [9:0]  a_ext;
    reg signed [9:0]  m_ext;
    reg signed [9:0]  a_next;
    reg        [2:0]  booth_bits;

    always @(*) begin
        booth_bits = acc[2:0];
        a_ext      = $signed({{2{acc[16]}}, acc[16:9]});
        m_ext      = $signed({{2{m_reg[7]}}, m_reg});

        case (booth_bits)
            3'b000, 3'b111: a_next = a_ext;
            3'b001, 3'b010: a_next = a_ext + m_ext;
            3'b011:         a_next = a_ext + (m_ext <<< 1);
            3'b100:         a_next = a_ext - (m_ext <<< 1);
            3'b101, 3'b110: a_next = a_ext - m_ext;
            default:        a_next = a_ext;
        endcase
    end

    // -------------------------------------------------------------------------
    // Register State & Datapath (Reset Asinkron Active-Low)
    // -------------------------------------------------------------------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state       <= S_IDLE;
            m_reg       <= 8'sd0;
            acc         <= 17'd0;
            iter_cnt    <= 2'd0;
            product_out <= 16'sd0;
            cycle_cnt   <= 4'd0;
        end else begin
            state <= next_state;
            case (state)
                S_IDLE: begin
                    cycle_cnt <= 4'd0;
                    iter_cnt  <= 2'd0;
                end
                S_LOAD: begin
                    m_reg     <= a_in;
                    acc       <= {8'd0, b_in, 1'b0};
                    iter_cnt  <= 2'd0;
                    cycle_cnt <= 4'd0;
                end
                S_CALC: begin
                    // Geser kanan aritmatika 2-bit sekaligus simpan a_next
                    acc       <= {a_next[9:0], acc[8:2]};
                    iter_cnt  <= iter_cnt + 2'd1;
                    cycle_cnt <= cycle_cnt + 4'd1;
                    if (iter_cnt == 2'd3) begin
                        product_out <= $signed({a_next[9:0], acc[8:3]});
                    end
                end
                S_DONE: begin
                    // Tahan hasil product_out & cycle_cnt sampai kembali ke IDLE
                end
                default: begin
                    state <= S_IDLE;
                end
            endcase
        end
    end

    // -------------------------------------------------------------------------
    // Logika Transisi FSM & Sinyal Kontrol Output
    // -------------------------------------------------------------------------
    always @(*) begin
        next_state = state;
        done       = 1'b0;
        case (state)
            S_IDLE: begin
                if (start) begin
                    next_state = S_LOAD;
                end
            end
            S_LOAD: begin
                next_state = S_CALC;
            end
            S_CALC: begin
                if (iter_cnt == 2'd3) begin
                    next_state = S_DONE;
                end
            end
            S_DONE: begin
                done = 1'b1;
                if (!start) begin
                    next_state = S_IDLE;
                end
            end
            default: begin
                next_state = S_IDLE;
            end
        endcase
    end

endmodule
