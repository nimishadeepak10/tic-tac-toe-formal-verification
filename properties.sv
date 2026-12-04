// Formal checker for tic_tac_toe.sv — properties organized by category below.
module properties (
    input logic clk,
    input logic rst_n,
    input logic [1:0] p0_row,    
    input logic [1:0] p0_col,    
    input logic p0_valid,
    input logic p0_ready,
    input logic [1:0] p1_row,
    input logic [1:0] p1_col,
    input logic p1_valid,
    input logic p1_ready,
    input logic [1:0] win,
    input logic tie,
    input [8:0] p0_mask,
    input [8:0] p1_mask,
    input turn,
    input game_over,
);

// ---- Internal wiring, recomputed independently from the DUT's own logic ----
logic p0_fire, p1_fire;
logic legal;
logic [1:0] row, col;
logic [3:0] idx;
logic [8:0] onehot;
logic in_range, cell_free;

assign p0_fire = p0_valid && p0_ready;
assign p1_fire = p1_valid && p1_ready;

assign row       = p0_fire ? p0_row : p1_row;
assign col       = p0_fire ? p0_col : p1_col;
assign in_range  = (row < 2'd3) && (col < 2'd3);
assign idx       = row * 4'd3 + col;
assign onehot    = in_range ? (9'b1 << idx) : 9'b0;
assign cell_free = ((p0_mask | p1_mask) & onehot) == 9'b0;
assign legal     = (p0_fire || p1_fire) && in_range && cell_free;

// ---- Independent win-line check (written fresh from the board layout, not copied from the DUT's has_line) ----
function automatic logic mask_has_line(input logic [8:0] m);
    mask_has_line =
        (m[0] && m[1] && m[2]) ||   // row 0
        (m[3] && m[4] && m[5]) ||   // row 1
        (m[6] && m[7] && m[8]) ||   // row 2
        (m[0] && m[3] && m[6]) ||   // column 0
        (m[1] && m[4] && m[7]) ||   // column 1
        (m[2] && m[5] && m[8]) ||   // column 2
        (m[0] && m[4] && m[8]) ||   // main diagonal
        (m[2] && m[4] && m[6]);     // other diagonal
endfunction

// ---- Setup: $past validity tracking + forced clean reset at step 0 ----
reg f_past_valid = 1'b0;
always @(posedge clk) f_past_valid <= 1'b1;

always @(*) if(!f_past_valid) assume (!rst_n);

// ---- Reset check: board/state must be clear the cycle after reset ----
always @(posedge clk) if (f_past_valid && !$past(rst_n)) begin
    assert (turn == 1'b0);
    assert (p0_mask == 9'b0);
    assert (p1_mask == 9'b0);
    assert (game_over == 1'b0);
    assert (win == 2'b00);
    assert (tie == 1'b0);
end 

// Assumptions — constraints on player input behavior (environment, not design)
always @(posedge clk) if (f_past_valid && $past(rst_n)) begin

    if ($past(p0_valid && !p0_ready)) begin
        asm_p0_stable_when_waiting: assume (p0_valid);
        asm_p0_row_stable: assume (p0_row == $past(p0_row));
        asm_p0_col_stable: assume (p0_col == $past(p0_col));
    end

    if ($past(p1_valid && !p1_ready)) begin
        asm_p1_stable_when_waiting: assume (p1_valid);
        asm_p1_row_stable: assume (p1_row == $past(p1_row));
        asm_p1_col_stable: assume (p1_col == $past(p1_col));
    end
end 

// Assertions
always @(posedge clk) if (f_past_valid && $past(rst_n)) begin

    // ---- Core handshake / legality ----
    ap_no_double_fire: assert (!(p0_fire && p1_fire));

    // ---- Board ownership invariant ----
    ap_no_shared_cell: assert ((p0_mask & p1_mask) == 9'b0);

    // ---- Win value invariant ----
    ap_win_never_11: assert (win != 2'b11);

    // ---- Move-count invariants ----
    ap_max_nine_moves: assert (($countones(p0_mask) + $countones(p1_mask)) <= 4'd9);

    ap_move_count_balance: assert ((($countones(p0_mask) - $countones(p1_mask)) == 1'b1) || (($countones(p0_mask) - $countones(p1_mask)) == 1'b0));

    // ---- Induction helper: ties turn to move counts (needed for k-induction, not just BMC) ----
    if (turn == 1'd0) begin
        ap_turn_matches_counts_p0: assert ($countones(p0_mask) == $countones(p1_mask));
    end

    if (turn == 1'd1) begin
        ap_turn_matches_counts_p1: assert ($countones(p0_mask) == ($countones(p1_mask) + 1));
    end

    // ---- Win/tie timing invariants ----
    if (win) begin 
        ap_win_needs_five_moves: assert (($countones(p0_mask) + $countones(p1_mask)) >= 4'd5);
    end

    if (tie) begin
        ap_tie_needs_nine_moves: assert (($countones(p0_mask) + $countones(p1_mask)) == 4'd9);
    end

    // ---- Win-line correctness (independent recheck, not trusting the DUT's own win logic) ----
    if (win == 2'b01) begin
        ap_p0_win_has_line: assert (mask_has_line(p0_mask));
    end

    if (win == 2'b10) begin
        ap_p1_win_has_line: assert (mask_has_line(p1_mask));
    end

    // ---- Game-over stability (sticky: nothing changes once the game ends) ----
    if ($past(game_over == 1'b1)) begin
        ap_game_over_stable: assert (game_over == 1'b1);
        ap_p0_mask_frozen: assert (p0_mask == $past(p0_mask));
        ap_p1_mask_frozen: assert (p1_mask == $past(p1_mask));
        ap_win_frozen: assert (win == $past(win));
        ap_tie_frozen: assert (tie == $past(tie));
    end

    // ---- Turn alternation ----
    if ($past(p0_fire) && $past(legal) && !game_over) begin
        ap_p1_turn: assert (p1_ready);
        ap_not_p0_turn: assert (!p0_ready);
    end

    if ($past(p1_fire) && $past(legal) && !game_over) begin
        ap_p0_turn: assert (p0_ready);
        ap_not_p1_turn: assert (!p1_ready);
    end

    // ---- Out-of-range move handling ----
    if (($past(p0_fire) || $past(p1_fire)) && !$past(in_range)) begin
        ap_p0_mask_stable_out_of_range: assert (p0_mask == $past(p0_mask));
        ap_p1_mask_stable_out_of_range: assert (p1_mask == $past(p1_mask));
        ap_turn_stable_out_of_range: assert (turn == $past(turn));
    end

    // ---- Win/tie <-> game_over consistency ----
    if (game_over) begin
        ap_check_game_over: assert ((win ==2'b10) || (win == 2'b01) || (tie == 1'b1));
    end

end

// Cover
always @(posedge clk) if (f_past_valid && $past(rst_n)) begin

    // ---- Core handshake / legality ----
    cp_no_double_fire: cover (!(p0_fire && p1_fire));
    //cp_two_occurances_of_p0: cover ($past(p0_fire) && $past(legal) && p0_ready);
    //cp_two_occurances_of_p1: cover ($past(p1_fire) && $past(legal) && p1_ready);

    // ---- Turn alternation ----
    cp_turn_p0_to_p1: cover ($past(p0_fire) && $past(legal) && p1_ready);
    cp_turn_p1_to_p0: cover ($past(p1_fire) && $past(legal) && p0_ready);

    // ---- Out-of-range move handling ----
    cp_fired_out_of_range: cover (($past(p0_fire) || $past(p1_fire)) && !$past(in_range));

    // ---- Win reachability ----
    cp_win_p1: cover (win == 2'b10);
    cp_win_p0: cover (win == 2'b01);
    cp_win_at_five_moves: cover ((win != 2'b00) && ($countones(p0_mask) + $countones(p1_mask)) == 4'd5);

    // ---- Game-over reachability ----
    cp_game_over: cover (game_over);
    cp_game_over_stable: cover ($past(game_over) && game_over);

    // ---- Move-count / tie reachability ----
    cp_board_full: cover ((($countones(p0_mask) + $countones(p1_mask)) == 4'd9));
    cp_tie_reached: cover (tie);

    // ---- Win-line correctness reachability ----
    cp_p0_win_has_line: cover (win == 2'b01 && mask_has_line(p0_mask));
    cp_p1_win_has_line: cover (win == 2'b10 && mask_has_line(p1_mask));

end
endmodule
