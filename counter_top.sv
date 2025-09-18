module top ();
  bit clk;
  always #5 clk = ~clk;
  counter_interface v_if (clk);
  counter_tb counter_tb_ (v_if);
  counter counter_ (v_if);
  bind counter counter_sva counter_sva_ (v_if);
endmodule
