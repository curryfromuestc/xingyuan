// Reusable verification components for the streaming MAC unit:
//   - reference model        : the golden out = a*b + c
//   - constrained-random txn : data biased toward signed corner cases
//   - in-order scoreboard    : for the basic single-stream DUT
//   - id-keyed scoreboard    : for the out-of-order DUT (no loss / no dup check)
package mac_tb_pkg;
  import mac_pkg::*;

  // -------- golden reference model ----------------------------------------
  function automatic logic signed [OW-1:0] ref_mac(
      input logic signed [DW-1:0] a,
      input logic signed [DW-1:0] b,
      input logic signed [DW-1:0] c);
    return a * b + c;
  endfunction

  // -------- constrained-random transaction --------------------------------
  class mac_txn;
    rand bit signed [DW-1:0] a;
    rand bit signed [DW-1:0] b;
    rand bit signed [DW-1:0] c;
    rand bit       [IDW-1:0] id;

    // Hit the corners (min/max/zero) far more often than a flat distribution
    // would, so the +-extreme "overflow boundary" cases are well exercised.
    constraint c_corners {
      a dist { -128 := 3, 127 := 3, 0 := 2, -1 := 1, 1 := 1, [-127:-2] := 4, [2:126] := 4 };
      b dist { -128 := 3, 127 := 3, 0 := 2, -1 := 1, 1 := 1, [-127:-2] := 4, [2:126] := 4 };
      c dist { -128 := 3, 127 := 3, 0 := 2, -1 := 1, 1 := 1, [-127:-2] := 4, [2:126] := 4 };
    }

    function logic signed [OW-1:0] expected();
      return ref_mac(a, b, c);
    endfunction

    function string convert2string();
      return $sformatf("a=%0d b=%0d c=%0d id=%0d -> exp=%0d",
                       a, b, c, id, expected());
    endfunction
  endclass

  // -------- in-order scoreboard (basic DUT) -------------------------------
  class mac_scoreboard_io;
    logic signed [OW-1:0] exp_q[$];
    int unsigned checked;
    int unsigned errors;

    function void push(logic signed [OW-1:0] v);
      exp_q.push_back(v);
    endfunction

    // returns 1 on mismatch
    function bit observe(logic signed [OW-1:0] got);
      logic signed [OW-1:0] e;
      if (exp_q.size() == 0) begin
        errors++;
        $error("[SB] unexpected output %0d (queue empty)", got);
        return 1;
      end
      e = exp_q.pop_front();
      checked++;
      if (got !== e) begin
        errors++;
        $error("[SB] mismatch: got=%0d exp=%0d", got, e);
        return 1;
      end
      return 0;
    endfunction

    function int unsigned outstanding(); return exp_q.size(); endfunction
    function void flush(); exp_q.delete(); endfunction
  endclass

  // -------- id-keyed scoreboard (out-of-order DUT) ------------------------
  // Contract: at most one transaction outstanding per id. Each id returns
  // exactly once with the correct value; out-of-order is allowed.
  class mac_scoreboard_ooo;
    logic signed [OW-1:0] exp[int];   // id -> expected value
    int unsigned checked;
    int unsigned errors;

    function void add(int id, logic signed [OW-1:0] v);
      if (exp.exists(id)) begin
        errors++;
        $error("[SB] id %0d allocated while still outstanding", id);
      end
      exp[id] = v;
    endfunction

    // returns 1 on any violation (unknown id, duplicate, or wrong value)
    function bit observe(int id, logic signed [OW-1:0] got);
      logic signed [OW-1:0] e;
      if (!exp.exists(id)) begin
        errors++;
        $error("[SB] output for unknown/duplicate id %0d (got=%0d)", id, got);
        return 1;
      end
      e = exp[id];
      exp.delete(id);
      checked++;
      if (got !== e) begin
        errors++;
        $error("[SB] id %0d mismatch: got=%0d exp=%0d", id, got, e);
        return 1;
      end
      return 0;
    endfunction

    function bit busy(int id);    return exp.exists(id); endfunction
    function int outstanding();   return exp.num();      endfunction
    function void flush();        exp.delete();          endfunction
  endclass
endpackage
