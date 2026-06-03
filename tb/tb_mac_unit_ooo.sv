// Self-checking testbench for the out-of-order MAC unit.
//
// A free-id pool guarantees at most one outstanding transaction per id (the DUT
// contract). For each transaction a free id is reserved, the three operands are
// pushed onto the per-channel queues with independent random delays (so they can
// arrive skewed and interleaved with other ids), and the golden value is added
// to an id-keyed scoreboard. The monitor checks every output by id (correct
// value, no unknown/duplicate id), returns the id to the pool, and counts how
// often a result returns out of generation order (evidence that OOO truly
// happens). Heavy backpressure exhausts the pool to exercise 16 in-flight ids
// and the per-id reuse backpressure (a_rdy = ~ga[id]).

`ifndef PIPE_STAGES
  `define PIPE_STAGES 1
`endif

module tb_mac_unit_ooo;
  import mac_pkg::*;
  import mac_tb_pkg::*;

  logic clk = 0;
  logic rst_n;
  always #5 clk = ~clk;

  // ---- DUT ----------------------------------------------------------------
  logic [DW-1:0]  din  [0:2];
  logic [IDW-1:0] iid  [0:2];
  logic           dvld [0:2];
  wire            drdy [0:2];
  wire  [OW-1:0]  out;
  wire  [IDW-1:0] out_id;
  wire            out_vld;
  logic           out_rdy;

  mac_unit_ooo #(.PIPE_STAGES(`PIPE_STAGES)) u_dut (
    .clk, .rst_n,
    .a(din[0]), .a_id(iid[0]), .a_vld(dvld[0]), .a_rdy(drdy[0]),
    .b(din[1]), .b_id(iid[1]), .b_vld(dvld[1]), .b_rdy(drdy[1]),
    .c(din[2]), .c_id(iid[2]), .c_vld(dvld[2]), .c_rdy(drdy[2]),
    .out(out), .out_id(out_id), .out_vld(out_vld), .out_rdy(out_rdy)
  );

  // ---- stimulus / scoreboard ---------------------------------------------
  typedef struct { int dly; logic [DW-1:0] dat; logic [IDW-1:0] id; } item_t;
  item_t qa[$], qb[$], qc[$];
  mac_scoreboard_ooo sb;

  int  free_ids[$];          // currently reusable ids
  int  order_q[$];           // outstanding ids in generation order (for OOO metric)
  bit          bp_en;
  int unsigned gen_cnt, recv_cnt, ooo_events, peak_inflight;

  function automatic void reset_pool();
    free_ids.delete();
    for (int i = 0; i < NID; i++) free_ids.push_back(i);
    order_q.delete();
  endfunction

  // ---- background threads -------------------------------------------------
  task automatic driver(int ch, ref item_t q[$]);
    item_t it;
    dvld[ch] <= 1'b0;
    forever begin
      @(posedge clk);
      if (!rst_n)        begin dvld[ch] <= 1'b0; continue; end
      if (q.size() == 0) continue;
      it = q.pop_front();
      for (int g = 0; g < it.dly && rst_n; g++) @(posedge clk);
      if (!rst_n)        begin dvld[ch] <= 1'b0; continue; end
      dvld[ch] <= 1'b1; din[ch] <= it.dat; iid[ch] <= it.id;
      forever begin
        @(posedge clk);
        if (!rst_n)   begin dvld[ch] <= 1'b0; break; end
        if (drdy[ch]) begin dvld[ch] <= 1'b0; break; end
      end
    end
  endtask

  task automatic backpressure();
    forever begin
      if (!bp_en) begin out_rdy <= 1'b1; @(posedge clk); continue; end
      out_rdy <= 1'b1; repeat ($urandom_range(1, 5))  @(posedge clk);
      out_rdy <= 1'b0; repeat ($urandom_range(3, 20)) @(posedge clk);
    end
  endtask

  task automatic monitor();
    int id, k;
    forever begin
      @(posedge clk);
      if (rst_n && out_vld && out_rdy) begin
        id = out_id;
        void'(sb.observe(id, out));
        if (order_q.size() > 0 && order_q[0] != id) ooo_events++;  // returned early
        foreach (order_q[k]) if (order_q[k] == id) begin order_q.delete(k); break; end
        free_ids.push_back(id);
        recv_cnt++;
      end
    end
  endtask

  // ---- generation ---------------------------------------------------------
  task automatic gen_txns(int n, int gmax);
    mac_txn tr;
    int id, pick, k;
    for (int t = 0; t < n; t++) begin
      while (free_ids.size() == 0) @(posedge clk);   // throttle to <=16 in flight
      pick = $urandom_range(0, free_ids.size() - 1);
      id   = free_ids[pick];
      free_ids.delete(pick);
      tr = new();
      if (!tr.randomize()) $fatal(1, "randomize failed");
      begin
        item_t ia, ib, ic;
        ia.dly = $urandom_range(0, gmax); ia.dat = tr.a; ia.id = id[IDW-1:0]; qa.push_back(ia);
        ib.dly = $urandom_range(0, gmax); ib.dat = tr.b; ib.id = id[IDW-1:0]; qb.push_back(ib);
        ic.dly = $urandom_range(0, gmax); ic.dat = tr.c; ic.id = id[IDW-1:0]; qc.push_back(ic);
      end
      sb.add(id, ref_mac(tr.a, tr.b, tr.c));
      order_q.push_back(id);
      if ((NID - free_ids.size()) > peak_inflight) peak_inflight = NID - free_ids.size();
      gen_cnt++;
    end
  endtask

  task automatic wait_drain();
    while (qa.size() || qb.size() || qc.size() || sb.outstanding() != 0)
      @(posedge clk);
    repeat (`PIPE_STAGES + 8) @(posedge clk);
  endtask

  // ---- scenarios ----------------------------------------------------------
  task automatic scn_tight();
    $display("[%0t] scenario: ooo tight arrival (gmax=0)", $time);
    bp_en = 0; gen_txns(50, 0); wait_drain();
  endtask

  task automatic scn_skew();
    $display("[%0t] scenario: ooo skewed arrival (gmax=8)", $time);
    bp_en = 0; gen_txns(200, 8); wait_drain();
  endtask

  task automatic scn_saturate();
    $display("[%0t] scenario: ooo saturate 16 in-flight + heavy backpressure", $time);
    bp_en = 1; gen_txns(800, 10); wait_drain();
  endtask

  task automatic scn_reset_recovery();
    $display("[%0t] scenario: ooo reset interrupt + recovery", $time);
    bp_en = 1;
    gen_txns(60, 3);
    repeat (15) @(posedge clk);
    qa.delete(); qb.delete(); qc.delete();
    rst_n = 1'b0;
    repeat (5) @(posedge clk);
    if (out_vld !== 1'b0) begin sb.errors++; $error("out_vld not low during reset"); end
    rst_n = 1'b1;
    @(posedge clk);
    sb.flush(); reset_pool();          // discard all pre-reset state
    if (out_vld !== 1'b0) begin sb.errors++; $error("spurious out_vld after reset"); end
    gen_txns(400, 5);
    wait_drain();
  endtask

  // ---- main ---------------------------------------------------------------
  initial begin
    string fn;
    int    seed;
    sb = new();
    reset_pool();
    if ($value$plusargs("SEED=%d", seed)) begin $display("seed=%0d", seed); void'($urandom(seed)); end
    if (!$value$plusargs("fsdb=%s", fn)) fn = "wave.fsdb";
    $fsdbDumpfile(fn);
    $fsdbDumpvars(0, tb_mac_unit_ooo);

    for (int ch = 0; ch < 3; ch++) begin dvld[ch] = 0; din[ch] = 0; iid[ch] = 0; end
    out_rdy = 0; bp_en = 0; rst_n = 0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (2) @(posedge clk);

    fork
      driver(0, qa); driver(1, qb); driver(2, qc);
      backpressure(); monitor();
    join_none

    scn_tight();
    scn_skew();
    scn_saturate();
    scn_reset_recovery();

    repeat (20) @(posedge clk);
    $display("==== OOO PIPE_STAGES=%0d : gen=%0d recv=%0d checked=%0d ooo_returns=%0d peak_inflight=%0d errors=%0d ====",
             `PIPE_STAGES, gen_cnt, recv_cnt, sb.checked, ooo_events, peak_inflight, sb.errors);
    if (sb.errors != 0 || sb.outstanding() != 0 || sb.checked == 0) begin
      $display("TEST FAILED");
      $fatal(1, "ooo MAC test failed");
    end
    if (ooo_events == 0)
      $display("NOTE: no out-of-order returns observed this run");
    $display("TEST PASSED");
    $finish;
  end

  initial begin
    repeat (8_000_000) @(posedge clk);
    $display("[%0t] WATCHDOG TIMEOUT (possible deadlock)", $time);
    $fatal(1, "watchdog");
  end

  // ---- protocol assertions ------------------------------------------------
  a_out_hold: assert property (@(posedge clk) disable iff (!rst_n)
      (out_vld && !out_rdy) |=> (out_vld && $stable(out) && $stable(out_id)))
    else $error("output dropped/changed before handshake");
  a_out_known: assert property (@(posedge clk) disable iff (!rst_n)
      out_vld |-> (!$isunknown(out) && !$isunknown(out_id)))
    else $error("out/out_id X while out_vld high");

  genvar gi;
  generate for (gi = 0; gi < 3; gi++) begin : g_in_chk
    assert property (@(posedge clk) disable iff (!rst_n)
        (dvld[gi] && !drdy[gi]) |=> (dvld[gi] && $stable(din[gi]) && $stable(iid[gi])))
      else $error("input channel %0d changed before handshake", gi);
  end endgenerate
endmodule
