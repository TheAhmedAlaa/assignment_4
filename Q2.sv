package pkg_Q1;
  parameter WIDTH = 4;
  parameter MAX = {WIDTH{1'b1}};
  class counter_class;
    rand logic rst_n;
    bit clk;
    rand logic load_n;
    rand logic up_down;
    rand logic ce;
    rand logic [WIDTH-1:0] data_load;
    reg [WIDTH-1:0] count_out;
    constraint cons {
      rst_n dist {
        0 := 10,
        1 := 90
      };
      ce dist {
        0 := 30,
        1 := 70
      };
      load_n dist {
        0 := 70,
        1 := 30
      };
      up_down dist{
        0:=50,
        1:=50
      };
    }
    covergroup Q2 @(posedge clk);
      load: coverpoint data_load iff (~load_n && rst_n);
      countout_1: coverpoint count_out iff (rst_n && ce && up_down);
      countout_transition_1: coverpoint count_out iff (rst_n && ce && up_down) {
        option.auto_bin_max = 0; bins max_zero = (MAX => 0);
      }
      countout_2: coverpoint count_out iff (rst_n && ce && ~up_down);
      countout_transition_2: coverpoint count_out iff (rst_n && ce && ~up_down) {
        option.auto_bin_max = 0; bins zero_max = (0 => MAX);
      }
    endgroup : Q2
    function new();
      Q2 = new;
    endfunction
  endclass
endpackage
