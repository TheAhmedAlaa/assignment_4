import pkg_Q1::*;
module counter_tb (
    counter_interface.TEST v_if
);
  counter_class counter_;
  always @(v_if.clk) begin
    counter_.clk = v_if.clk;
    counter_.count_out = v_if.count_out;
  end
  initial begin
    counter_ = new();
    //for looping
    for (int i = 0; i < 1000; i++) begin
      assert (counter_.randomize());
      v_if.rst_n = counter_.rst_n;
      v_if.up_down = counter_.up_down;
      v_if.load_n = counter_.load_n;
      v_if.ce = counter_.ce;
      v_if.data_load = counter_.data_load;
      @(negedge v_if.clk);
    end
    $stop;
  end
endmodule
