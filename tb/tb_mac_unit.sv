// Self-checking testbench for the basic streaming MAC unit.
//
// Structure (non-UVM, but with separated roles):
//   - driver(ch)     : per-channel stimulus; asserts valid without waiting for
//                      ready and holds it until handshake (protocol-correct).
//   - backpressure() : randomizes out_rdy, including long 3..20 cycle stalls.
//   - monitor()      : samples output handshakes and forwards to the scoreboard.
//   - scoreboard     : in-order golden compare (mac_scoreboard_io).
//   - reference model: ref_mac() in mac_tb_pkg.
// Scenarios: same-cycle, skew, backpressure, +-boundary, random, reset-recovery.

`ifndef PIPE_STAGES
  `define PIPE_STAGES 1
`endif

module tb_mac_unit;
  import mac_pkg::*;
  import mac_tb_pkg::*;

  // ---- clock / reset ------------------------------------------------------
  logic clk = 0;
  logic rst_n;
  always #5 clk = ~clk;   // 100 MHz

  // ---- DUT connections ----------------------------------------------------
  logic [DW-1:0] din  [0:2];
  logic          dvld [0:2];
  wire           drdy [0:2];
  wire  [OW-1:0] out;
  wire           out_vld;
  logic          out_rdy;

  mac_unit #(.PIPE_STAGES(`PIPE_STAGES)) u_dut (
    .clk, .rst_n,
    .a(din[0]), .a_vld(dvld[0]), .a_rdy(drdy[0]),
    .b(din[1]), .b_vld(dvld[1]), .b_rdy(drdy[1]),
    .c(din[2]), .c_vld(dvld[2]), .c_rdy(drdy[2]),
    .out(out), .out_vld(out_vld), .out_rdy(out_rdy)
  );

  // ---- stimulus queues / scoreboard --------------------------------------
  typedef struct { int dly; logic [DW-1:0] dat; } item_t;
  item_t qa[$], qb[$], qc[$];
  mac_scoreboard_io sb;

  bit          bp_en;     // 1 = randomize backpressure, 0 = out_rdy held high
  int unsigned sent, recv;

  // ---- helpers ------------------------------------------------------------
  function automatic void gen_one(logic signed [DW-1:0] a,
                                  logic signed [DW-1:0] b,
                                  logic signed [DW-1:0] c,
                                  int da = 0, int db = 0, int dc = 0);
    item_t ia, ib, ic;
    ia.dly = da; ia.dat = a; qa.push_back(ia);
    ib.dly = db; ib.dat = b; qb.push_back(ib);
    ic.dly = dc; ic.dat = c; qc.push_back(ic);
    sb.push(ref_mac(a, b, c));
    sent++;
  endfunction

  function automatic void gen_rand(int gmax = 5);
    mac_txn t = new();
    if (!t.randomize()) $fatal(1, "randomize failed");
    gen_one(t.a, t.b, t.c,
            $urandom_range(0, gmax), $urandom_range(0, gmax), $urandom_range(0, gmax));
  endfunction

  task automatic wait_drain();
    while (qa.size() || qb.size() || qc.size() || sb.outstanding() != 0)
      @(posedge clk);
    repeat (`PIPE_STAGES + 6) @(posedge clk);
  endtask

  // ---- background threads -------------------------------------------------
  task automatic driver(int ch, ref item_t q[$]);
    item_t it;
    dvld[ch] <= 1'b0;
    forever begin
      @(posedge clk);
      if (!rst_n)          begin dvld[ch] <= 1'b0; continue; end  // idle in reset
      if (q.size() == 0)   continue;
      it = q.pop_front();
      for (int g = 0; g < it.dly && rst_n; g++) @(posedge clk);   // gap, valid LOW
      if (!rst_n)          begin dvld[ch] <= 1'b0; continue; end
      dvld[ch] <= 1'b1; din[ch] <= it.dat;     // assert without checking ready
      forever begin
        @(posedge clk);
        if (!rst_n)        begin dvld[ch] <= 1'b0; break; end     // abandon on reset
        if (drdy[ch])      begin dvld[ch] <= 1'b0; break; end     // handshake done
      end
    end
  endtask

  task automatic backpressure();
    forever begin
      if (!bp_en) begin out_rdy <= 1'b1; @(posedge clk); continue; end
      out_rdy <= 1'b1; repeat ($urandom_range(1, 6))  @(posedge clk);
      out_rdy <= 1'b0; repeat ($urandom_range(3, 20)) @(posedge clk);
    end
  endtask

  task automatic monitor();
    forever begin
      @(posedge clk);
      if (rst_n && out_vld && out_rdy) begin
        void'(sb.observe(out));
        recv++;
      end
    end
  endtask

  // ---- scenarios ----------------------------------------------------------
  task automatic scn_same_cycle();
    $display("[%0t] scenario: same-cycle arrival", $time);
    bp_en = 0;
    repeat (30) gen_one($urandom, $urandom, $urandom, 0, 0, 0);
    wait_drain();
  endtask

  task automatic scn_skew();
    $display("[%0t] scenario: skewed arrival", $time);
    bp_en = 0;
    for (int i = 0; i < 30; i++)
      gen_one($urandom, $urandom, $urandom,
              $urandom_range(0, 6), $urandom_range(0, 6), $urandom_range(0, 6));
    wait_drain();
  endtask

  task automatic scn_backpressure();
    $display("[%0t] scenario: heavy backpressure (3..20 cycle stalls)", $time);
    bp_en = 1;
    for (int i = 0; i < 60; i++) gen_rand(3);
    wait_drain();
  endtask

  task automatic scn_boundary();
    automatic logic signed [DW-1:0] cn[] = '{ -128, -127, -1, 0, 1, 126, 127 };
    $display("[%0t] scenario: +-boundary exhaustive (%0d cases)",
             $time, cn.size()**3);
    bp_en = 1;
    foreach (cn[i]) foreach (cn[j]) foreach (cn[k])
      gen_one(cn[i], cn[j], cn[k],
              $urandom_range(0, 3), $urandom_range(0, 3), $urandom_range(0, 3));
    wait_drain();
  endtask

  task automatic scn_random(int n);
    $display("[%0t] scenario: random regression (%0d txns)", $time, n);
    bp_en = 1;
    for (int i = 0; i < n; i++) gen_rand(5);
    wait_drain();
  endtask

  task automatic scn_reset_recovery();
    $display("[%0t] scenario: reset interrupt + recovery", $time);
    bp_en = 1;
    for (int i = 0; i < 40; i++) gen_rand(2);  // create in-flight work
    repeat (12) @(posedge clk);                // let some enter the pipe

    // Assert reset mid-flight. Reset-aware drivers self-idle and abandon their
    // in-flight item; no thread is killed or re-forked.
    qa.delete(); qb.delete(); qc.delete();     // stop feeding new work
    rst_n = 1'b0;
    repeat (5) @(posedge clk);
    if (out_vld !== 1'b0)
      begin sb.errors++; $error("out_vld not low during reset"); end
    rst_n = 1'b1;
    @(posedge clk);
    sb.flush();                                // discard pre-reset expecteds
    if (out_vld !== 1'b0)
      begin sb.errors++; $error("spurious out_vld right after reset"); end

    for (int i = 0; i < 300; i++) gen_rand(4); // prove it works again
    wait_drain();
  endtask

  // ---- main ---------------------------------------------------------------
  initial begin
    string fn;
    int    seed;
    sb = new();
    if ($value$plusargs("SEED=%d", seed)) begin
      $display("seed=%0d", seed);
      void'($urandom(seed));
    end
    if (!$value$plusargs("fsdb=%s", fn)) fn = "wave.fsdb";
    $fsdbDumpfile(fn);
    $fsdbDumpvars(0, tb_mac_unit);

    // init + reset
    for (int ch = 0; ch < 3; ch++) begin dvld[ch] = 0; din[ch] = 0; end
    out_rdy = 0; bp_en = 0; rst_n = 0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    fork : BG
      driver(0, qa); driver(1, qb); driver(2, qc);
      backpressure(); monitor();
    join_none

    scn_same_cycle();
    scn_skew();
    scn_backpressure();
    scn_boundary();
    scn_random(1000);
    scn_reset_recovery();

    repeat (20) @(posedge clk);
    $display("==== PIPE_STAGES=%0d : sent=%0d recv=%0d checked=%0d errors=%0d ====",
             `PIPE_STAGES, sent, recv, sb.checked, sb.errors);
    if (sb.errors != 0 || sb.outstanding() != 0 || sb.checked == 0) begin
      $display("TEST FAILED");
      $fatal(1, "basic MAC test failed");
    end
    $display("TEST PASSED");
    $finish;
  end

  // ---- watchdog -----------------------------------------------------------
  initial begin
    repeat (5_000_000) @(posedge clk);
    $display("[%0t] WATCHDOG TIMEOUT (possible deadlock)", $time);
    $fatal(1, "watchdog");
  end

  // ---- protocol assertions ------------------------------------------------
  // Output valid must stay high with stable data until a handshake completes.
  property p_out_hold;
    @(posedge clk) disable iff (!rst_n)
      (out_vld && !out_rdy) |=> (out_vld && $stable(out));
  endproperty
  a_out_hold: assert property (p_out_hold)
    else $error("out_vld/out dropped or changed before handshake");

  a_out_known: assert property (@(posedge clk) disable iff (!rst_n)
      out_vld |-> !$isunknown(out))
    else $error("out is X/Z while out_vld high");

  // The drivers themselves must honor "valid stable until handshake".
  genvar gi;
  generate for (gi = 0; gi < 3; gi++) begin : g_in_chk
    assert property (@(posedge clk) disable iff (!rst_n)
        (dvld[gi] && !drdy[gi]) |=> (dvld[gi] && $stable(din[gi])))
      else $error("input channel %0d dropped valid before handshake", gi);
  end endgenerate
endmodule
