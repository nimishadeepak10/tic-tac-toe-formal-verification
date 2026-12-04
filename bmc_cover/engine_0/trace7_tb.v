`ifndef VERILATOR
module testbench;
  reg [4095:0] vcdfile;
  reg clock;
`else
module testbench(input clock, output reg genclock);
  initial genclock = 1;
`endif
  reg genclock = 1;
  reg [31:0] cycle = 0;
  reg [1:0] PI_p0_row;
  reg [1:0] PI_p1_col;
  reg [1:0] PI_p0_col;
  wire [0:0] PI_clk = clock;
  reg [0:0] PI_p1_valid;
  reg [0:0] PI_p0_valid;
  reg [1:0] PI_p1_row;
  reg [0:0] PI_rst_n;
  tic_tac_toe UUT (
    .p0_row(PI_p0_row),
    .p1_col(PI_p1_col),
    .p0_col(PI_p0_col),
    .clk(PI_clk),
    .p1_valid(PI_p1_valid),
    .p0_valid(PI_p0_valid),
    .p1_row(PI_p1_row),
    .rst_n(PI_rst_n)
  );
`ifndef VERILATOR
  initial begin
    if ($value$plusargs("vcd=%s", vcdfile)) begin
      $dumpfile(vcdfile);
      $dumpvars(0, testbench);
    end
    #5 clock = 0;
    while (genclock) begin
      #5 clock = 0;
      #5 clock = 1;
    end
  end
`endif
  initial begin
`ifndef VERILATOR
    #1;
`endif
    // UUT.formal_properties_inst.$auto$async2sync.\cc:107:execute$1706  = 1'b0;
    // UUT.formal_properties_inst.$auto$async2sync.\cc:116:execute$1680  = 1'b1;
    // UUT.formal_properties_inst.$auto$async2sync.\cc:116:execute$1686  = 1'b1;
    // UUT.formal_properties_inst.$auto$async2sync.\cc:116:execute$1692  = 1'b1;
    // UUT.formal_properties_inst.$auto$async2sync.\cc:116:execute$1698  = 1'b1;
    // UUT.formal_properties_inst.$auto$async2sync.\cc:116:execute$1704  = 1'b1;
    // UUT.formal_properties_inst.$auto$async2sync.\cc:116:execute$1710  = 1'b1;
    // UUT.formal_properties_inst.$auto$async2sync.\cc:116:execute$1716  = 1'b1;
    // UUT.formal_properties_inst.$auto$async2sync.\cc:116:execute$1722  = 1'b1;
    // UUT.formal_properties_inst.$auto$async2sync.\cc:116:execute$1728  = 1'b1;
    // UUT.formal_properties_inst.$auto$async2sync.\cc:116:execute$1734  = 1'b1;
    // UUT.formal_properties_inst.$auto$async2sync.\cc:116:execute$1740  = 1'b1;
    // UUT.formal_properties_inst.$auto$async2sync.\cc:116:execute$1746  = 1'b1;
    // UUT.formal_properties_inst.$auto$async2sync.\cc:116:execute$1752  = 1'b1;
    UUT.formal_properties_inst._witness_.anyinit_procdff_1399 = 1'b0;
    UUT.formal_properties_inst._witness_.anyinit_procdff_1400 = 1'b0;
    UUT.formal_properties_inst._witness_.anyinit_procdff_1401 = 1'b0;
    UUT.formal_properties_inst._witness_.anyinit_procdff_1402 = 1'b0;
    UUT.formal_properties_inst._witness_.anyinit_procdff_1403 = 1'b0;
    UUT.formal_properties_inst._witness_.anyinit_procdff_1404 = 1'b0;
    UUT.formal_properties_inst._witness_.anyinit_procdff_1405 = 1'b0;
    UUT.formal_properties_inst._witness_.anyinit_procdff_1406 = 1'b0;
    UUT.formal_properties_inst._witness_.anyinit_procdff_1407 = 1'b0;
    UUT.formal_properties_inst._witness_.anyinit_procdff_1424 = 1'b0;
    UUT.formal_properties_inst._witness_.anyinit_procdff_1425 = 1'b0;
    UUT.formal_properties_inst._witness_.anyinit_procdff_1426 = 2'b10;
    UUT.formal_properties_inst._witness_.anyinit_procdff_1427 = 2'b00;
    UUT.formal_properties_inst._witness_.anyinit_procdff_1428 = 1'b0;
    UUT.formal_properties_inst._witness_.anyinit_procdff_1429 = 2'b10;
    UUT.formal_properties_inst._witness_.anyinit_procdff_1430 = 2'b00;
    UUT.formal_properties_inst.f_past_valid = 1'b0;
    UUT.game_over = 1'b0;
    UUT.p0_mask = 9'b000000000;
    UUT.p1_mask = 9'b000000000;
    UUT.tie = 1'b0;
    UUT.turn = 1'b0;
    UUT.win = 2'b00;

    // state 0
    PI_p0_row = 2'b00;
    PI_p1_col = 2'b10;
    PI_p0_col = 2'b10;
    PI_p1_valid = 1'b0;
    PI_p0_valid = 1'b0;
    PI_p1_row = 2'b00;
    PI_rst_n = 1'b0;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_p0_row <= 2'b01;
      PI_p1_col <= 2'b00;
      PI_p0_col <= 2'b00;
      PI_p1_valid <= 1'b0;
      PI_p0_valid <= 1'b1;
      PI_p1_row <= 2'b01;
      PI_rst_n <= 1'b1;
    end

    // state 2
    if (cycle == 1) begin
      PI_p0_row <= 2'b00;
      PI_p1_col <= 2'b01;
      PI_p0_col <= 2'b00;
      PI_p1_valid <= 1'b1;
      PI_p0_valid <= 1'b0;
      PI_p1_row <= 2'b10;
      PI_rst_n <= 1'b1;
    end

    // state 3
    if (cycle == 2) begin
      PI_p0_row <= 2'b00;
      PI_p1_col <= 2'b01;
      PI_p0_col <= 2'b10;
      PI_p1_valid <= 1'b0;
      PI_p0_valid <= 1'b1;
      PI_p1_row <= 2'b10;
      PI_rst_n <= 1'b1;
    end

    // state 4
    if (cycle == 3) begin
      PI_p0_row <= 2'b10;
      PI_p1_col <= 2'b00;
      PI_p0_col <= 2'b10;
      PI_p1_valid <= 1'b1;
      PI_p0_valid <= 1'b1;
      PI_p1_row <= 2'b00;
      PI_rst_n <= 1'b1;
    end

    // state 5
    if (cycle == 4) begin
      PI_p0_row <= 2'b10;
      PI_p1_col <= 2'b00;
      PI_p0_col <= 2'b10;
      PI_p1_valid <= 1'b0;
      PI_p0_valid <= 1'b1;
      PI_p1_row <= 2'b00;
      PI_rst_n <= 1'b1;
    end

    // state 6
    if (cycle == 5) begin
      PI_p0_row <= 2'b01;
      PI_p1_col <= 2'b01;
      PI_p0_col <= 2'b01;
      PI_p1_valid <= 1'b1;
      PI_p0_valid <= 1'b1;
      PI_p1_row <= 2'b00;
      PI_rst_n <= 1'b1;
    end

    // state 7
    if (cycle == 6) begin
      PI_p0_row <= 2'b01;
      PI_p1_col <= 2'b10;
      PI_p0_col <= 2'b01;
      PI_p1_valid <= 1'b0;
      PI_p0_valid <= 1'b1;
      PI_p1_row <= 2'b10;
      PI_rst_n <= 1'b1;
    end

    // state 8
    if (cycle == 7) begin
      PI_p0_row <= 2'b01;
      PI_p1_col <= 2'b00;
      PI_p0_col <= 2'b10;
      PI_p1_valid <= 1'b1;
      PI_p0_valid <= 1'b1;
      PI_p1_row <= 2'b10;
      PI_rst_n <= 1'b1;
    end

    // state 9
    if (cycle == 8) begin
      PI_p0_row <= 2'b01;
      PI_p1_col <= 2'b00;
      PI_p0_col <= 2'b10;
      PI_p1_valid <= 1'b1;
      PI_p0_valid <= 1'b1;
      PI_p1_row <= 2'b10;
      PI_rst_n <= 1'b1;
    end

    // state 10
    if (cycle == 9) begin
      PI_p0_row <= 2'b00;
      PI_p1_col <= 2'b00;
      PI_p0_col <= 2'b00;
      PI_p1_valid <= 1'b1;
      PI_p0_valid <= 1'b0;
      PI_p1_row <= 2'b10;
      PI_rst_n <= 1'b0;
    end

    // state 11
    if (cycle == 10) begin
      PI_p0_row <= 2'b10;
      PI_p1_col <= 2'b10;
      PI_p0_col <= 2'b10;
      PI_p1_valid <= 1'b0;
      PI_p0_valid <= 1'b0;
      PI_p1_row <= 2'b00;
      PI_rst_n <= 1'b0;
    end

    genclock <= cycle < 11;
    cycle <= cycle + 1;
  end
endmodule
