module counter_sva (
    counter_interface.DUT v_if
);

  // 1- When load is active, count_out should equal data_load
  property first_assertion;
    disable iff(~v_if.rst_n)
      @(posedge v_if.clk) ~v_if.load_n |=> ($past(v_if.data_load) == v_if.count_out);
  endproperty
  first_assertion_: assert property (first_assertion)
    else $error("Assertion first_assertion failed!");
  first_assertion_c: cover property (first_assertion);

  // 2- When load_n=1 and ce=0, count_out must stay stable
  property secound_assertion;
    disable iff(~v_if.rst_n)
      @(posedge v_if.clk) (v_if.load_n && ~v_if.ce) |=> $stable(v_if.count_out);
  endproperty
  secound_assertion_: assert property (secound_assertion)
    else $error("Assertion secound_assertion failed!");
  secound_assertion_c: cover property (secound_assertion);

  // 3- When counting up
  property third_assertion;
    disable iff(~v_if.rst_n)
      @(posedge v_if.clk)
        (v_if.load_n && v_if.ce && v_if.up_down)
        |=> (v_if.count_out == $past(v_if.count_out) + 1'b1);
  endproperty
  third_assertion_: assert property (third_assertion)
    else $error("Assertion third_assertion failed!");
  third_assertion_c: cover property (third_assertion);

  // 4- When counting down
  property fourth_assertion;
    disable iff(~v_if.rst_n)
      @(posedge v_if.clk)
        (v_if.load_n && v_if.ce && ~v_if.up_down)
        |=> (v_if.count_out == $past(v_if.count_out) - 1'b1);
  endproperty
  fourth_assertion_: assert property (fourth_assertion)
    else $error("Assertion fourth_assertion failed!");
  fourth_assertion_c: cover property (fourth_assertion);

  // 5- After reset, output must be 0
  property fifth_assertion;
    @(posedge v_if.clk) ~v_if.rst_n |-> (v_if.count_out == 0);
  endproperty
  fifth_assertion_a: assert property (fifth_assertion)
    else $error("Assertion fifth_assertion failed!");
  fifth_assertion_c: cover property (fifth_assertion);

  // 6- When max_count is reached, next count is 0 (wrap around)
  property sixth_assertion;
    disable iff(~v_if.rst_n)
      @(posedge v_if.clk) v_if.max_count |-> (v_if.count_out== 4'b1111);
  endproperty
  sixth_assertion_: assert property (sixth_assertion)
    else $error("Assertion sixth_assertion failed!");
  sixth_assertion_c: cover property (sixth_assertion);

  // 7- When zero flag is high, count_out should be zero
  property seventh_assertion;
    @(posedge v_if.clk) v_if.zero |-> (v_if.count_out == 0);
  endproperty
  seventh_assertion_: assert property (seventh_assertion)
    else $error("Assertion seventh_assertion failed!");
  seventh_assertion_c: cover property (seventh_assertion);

endmodule
