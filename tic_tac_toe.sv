module tic_tac_toe (
    input  logic       clk,
    input  logic       rst_n,

    input  logic [1:0] p0_row,     // 0-2
    input  logic [1:0] p0_col,     // 0-2
    input  logic       p0_valid,
    output logic       p0_ready,

    input  logic [1:0] p1_row,
    input  logic [1:0] p1_col,
    input  logic       p1_valid,
    output logic       p1_ready,

    output logic [1:0] win,        // 2'b01 -> P0, 2'b10 -> P1
    output logic       tie
);

    // ------------------------------------------------------------
    // State: one 9-bit occupancy mask per player, idx = row*3 + col
    // ------------------------------------------------------------
    logic [8:0] p0_mask, p1_mask;
    logic       turn;              // 0 = P0, 1 = P1
    logic       game_over;

    function automatic logic has_line(input logic [8:0] m);
        has_line = (m[0] & m[1] & m[2]) | (m[3] & m[4] & m[5]) | (m[6] & m[7] & m[8]) |  // rows
                   (m[0] & m[3] & m[6]) | (m[1] & m[4] & m[7]) | (m[2] & m[5] & m[8]) |  // cols
                   (m[0] & m[4] & m[8]) | (m[2] & m[4] & m[6]);                          // diags
    endfunction

    // ------------------------------------------------------------
    // Handshake
    // ------------------------------------------------------------
    assign p0_ready = !game_over && (turn == 1'b0);
    assign p1_ready = !game_over && (turn == 1'b1);

    logic p0_fire, p1_fire;
    assign p0_fire = p0_valid && p0_ready;
    assign p1_fire = p1_valid && p1_ready;

    // ------------------------------------------------------------
    // Move decode
    // ------------------------------------------------------------
    logic [1:0] row, col;
    logic [3:0] idx;
    logic [8:0] onehot;
    logic       in_range, cell_free, legal;

    assign row       = p0_fire ? p0_row : p1_row;
    assign col       = p0_fire ? p0_col : p1_col;
    assign in_range  = (row < 2'd3) && (col < 2'd3);
    assign idx       = row * 4'd3 + col;
    assign onehot    = in_range ? (9'b1 << idx) : 9'b0;
    assign cell_free = ((p0_mask | p1_mask) & onehot) == 9'b0;
    assign legal     = (p0_fire || p1_fire) && in_range && cell_free;

    logic [8:0] p0_next, p1_next;
    assign p0_next = p0_fire ? (p0_mask | onehot) : p0_mask;
    assign p1_next = p1_fire ? (p1_mask | onehot) : p1_mask;

    // ------------------------------------------------------------
    // Sequential
    // ------------------------------------------------------------
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            p0_mask   <= '0;
            p1_mask   <= '0;
            turn      <= 1'b0;     // P0 goes first
            game_over <= 1'b0;
            win       <= 2'b00;
            tie       <= 1'b0;
        end else if (legal) begin
            p0_mask <= p0_next;
            p1_mask <= p1_next;
            turn    <= ~turn;

            if (p0_fire && has_line(p0_next)) begin
                win       <= 2'b01;
                game_over <= 1'b1;
            end else if (p1_fire && has_line(p1_next)) begin
                win       <= 2'b10;
                game_over <= 1'b1;
            end else if (&(p0_next | p1_next)) begin
                tie       <= 1'b1;
                game_over <= 1'b1;
            end
        end
        // illegal move (out of range / occupied): handshake completes,
        // nothing changes, same player must try again
    end

    `ifdef FORMAL 
        properties formal_properties_inst(.*);
    `endif

endmodule