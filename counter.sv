////////////////////////////////////////////////////////////////////////////////
// Author: Kareem Waseem
// Course: Digital Verification using SV & UVM
//
// Description: Counter Design 
// 
////////////////////////////////////////////////////////////////////////////////
module counter (
    counter_interface.DUT v_if
);
  parameter WIDTH = 4;
  always @(posedge v_if.clk or negedge v_if.rst_n) begin
    if (!v_if.rst_n) v_if.count_out <= 0;
    else if (!v_if.load_n) v_if.count_out <= v_if.data_load;
    else if (v_if.ce)
      if (v_if.up_down) v_if.count_out <= v_if.count_out + 1;
      else v_if.count_out <= v_if.count_out - 1;
  end

  assign v_if.max_count = (v_if.count_out == {WIDTH{1'b1}}) ? 1 : 0;
  assign v_if.zero = (v_if.count_out == 0) ? 1 : 0;

endmodule
