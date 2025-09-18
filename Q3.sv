package pkg_Q3;
  typedef enum bit [2:0] {
    OR,
    XOR,
    ADD,
    MULT,
    SHIFT,
    ROTATE,
    INVALID_6,
    INVALID_7
  } opcode_typedef;  //defining an opcode so it takes these values only 
  parameter MAXPOS = 3;
  parameter MAXNEG = -4;
  parameter ZERO = 0;  //parameters for easy use
  parameter INPUT_PRIORITY = "A";
  parameter FULL_ADDER = "ON";
  class ALSU_class;
    rand bit signed [2:0] A, B;  //we want to random
    bit clk;
    rand opcode_typedef opcode;
    rand opcode_typedef array[6];
    rand
    logic
        cin,
        serial_in,
        direction,
        red_op_A,
        red_op_B,
        bypass_A,
        bypass_B,
        rst;  //we want to random 
    constraint cons {
      rst dist {
        0 := 95,
        1 := 5
      };  //rst has 95% of it to work
      opcode dist {
        OR := 15,
        XOR := 15,
        ADD := 15,
        MULT := 15,
        SHIFT := 15,
        ROTATE := 15,
        INVALID_6 := 5,
        INVALID_7 := 5
      };
      bypass_A dist {
        0 := 95,
        1 := 5
      };
      bypass_B dist {
        0 := 95,
        1 := 5
      };
      if (opcode == ADD || opcode == MULT) {
        A dist {
          MAXPOS := 45,
          MAXNEG := 45,
          ZERO   := 30
        };
        B dist {
          MAXPOS := 45,
          MAXNEG := 45,
          ZERO   := 30
        };
      }  //if opcode is add or mult so it will achive these random values of a,b
      if ((opcode == OR || opcode == XOR) && red_op_A) {
        A dist {
          1 := 10,
          2 := 10,
          4 := 10
        };
        B == 0;
      }
      if ((opcode == OR || opcode == XOR) && red_op_B) {
        B dist {
          1 := 10,
          2 := 10,
          4 := 10
        };
        A == 0;
      }
    }
    constraint array_rand {
      foreach (array[i]) array[i] inside {OR, XOR, ADD, MULT, SHIFT, ROTATE};
      foreach (array[i]) foreach (array[j]) if (i != j) array[i] != array[j];
    }
    covergroup cvr_gp @(posedge clk);
      A_cp: coverpoint A {
        bins A_data_zero = {0};
        bins A_data_max = {MAXPOS};
        bins A_data_min = {MAXNEG};
        bins A_data_default = default;
        bins A_data_walkingones[] = {3'b001, 3'b010, 3'b100} iff (red_op_A);
      }

      B_cp: coverpoint B {
        bins B_data_zero = {0};
        bins B_data_max = {MAXPOS};
        bins B_data_min = {MAXNEG};
        bins B_data_default = default;
        bins B_data_walkingones[] = {3'b001, 3'b010, 3'b100} iff (~red_op_A && red_op_B);
      }
      ALSU_cv: coverpoint opcode {
        bins Bins_shift[] = {SHIFT, ROTATE};
        bins Bins_arith[] = {ADD, MULT};
        bins Bit_wise[] = {OR, XOR};
        bins add[] = {ADD};
        bins Bins_transition = (OR[*2] => XOR[*2] => ADD[*2] => MULT[*2] => SHIFT[*2] => ROTATE[*2]);
        illegal_bins Bins_invalid = {INVALID_6, INVALID_7};
        bins shift[] = {SHIFT};
        bins non_reduction[] = {SHIFT, ROTATE, ADD, MULT, INVALID_6, INVALID_7};
      }
      Cin_cv: coverpoint cin {bins cin_0 = {0}; bins cin_1 = {1};}
      reduction_A_cv: coverpoint red_op_A {bins red_op_A_1 = {1};}
      reduction_B_cv: coverpoint red_op_B {bins red_op_B_1 = {1};}
      direction_cv: coverpoint direction {bins direction_0 = {0}; bins direction_1 = {1};}
      serial_in_cv: coverpoint serial_in {bins serial_in_0 = {0}; bins serial_in_1 = {1};}
      cross A_cp, B_cp, ALSU_cv{
        bins MAX_MAX = binsof(ALSU_cv.Bins_arith) && binsof(A_cp.A_data_max) && binsof(B_cp.B_data_max);
        bins MAX_ZERO = binsof(ALSU_cv.Bins_arith) && binsof(A_cp.A_data_max) && binsof(B_cp.B_data_zero);
        bins MAX_MIN = binsof(ALSU_cv.Bins_arith) && binsof(A_cp.A_data_max) && binsof(B_cp.B_data_min);
        bins ZERO_MAX = binsof(ALSU_cv.Bins_arith) && binsof(A_cp.A_data_zero) && binsof(B_cp.B_data_max);
        bins ZERO_ZERO = binsof(ALSU_cv.Bins_arith) && binsof(A_cp.A_data_zero) && binsof(B_cp.B_data_zero);
        bins ZERO_MIN = binsof(ALSU_cv.Bins_arith) && binsof(A_cp.A_data_zero) && binsof(B_cp.B_data_min);
        bins MIN_MAX = binsof(ALSU_cv.Bins_arith) && binsof(A_cp.A_data_min) && binsof(B_cp.B_data_max);
        bins MIN_ZERO = binsof(ALSU_cv.Bins_arith) && binsof(A_cp.A_data_min) && binsof(B_cp.B_data_zero);
        bins MIN_MIN = binsof(ALSU_cv.Bins_arith) && binsof(A_cp.A_data_min) && binsof(B_cp.B_data_min);
        option.cross_auto_bin_max = 0;
      }
      cross ALSU_cv, Cin_cv{
        bins secound_zero = binsof (Cin_cv.cin_0) && binsof (ALSU_cv.add);
        bins secound_one = binsof (Cin_cv.cin_1) && binsof (ALSU_cv.add);
        option.cross_auto_bin_max = 0;
      }
      cross direction_cv, ALSU_cv{
        bins third_zero = binsof (direction_cv.direction_0) && binsof (ALSU_cv.Bins_shift);
        bins third_one = binsof (direction_cv.direction_1) && binsof (ALSU_cv.Bins_shift);
        option.cross_auto_bin_max = 0;
      }
      cross serial_in_cv, ALSU_cv{
        bins fourth_zero = binsof (ALSU_cv.shift) && binsof (serial_in_cv.serial_in_0);
        bins fourth_one = binsof (ALSU_cv.shift) && binsof (serial_in_cv.serial_in_1);
        option.cross_auto_bin_max = 0;
      }
      cross ALSU_cv, A_cp, B_cp{
        bins fifth_zero = binsof (ALSU_cv.Bit_wise) && binsof(
            A_cp.A_data_walkingones[3'b001]
        ) && binsof (B_cp.B_data_zero) ;
        bins fifth_first = binsof (ALSU_cv.Bit_wise) && binsof(
            A_cp.A_data_walkingones[3'b010]
        ) && binsof (B_cp.B_data_zero) ;
        bins fifth_secound = binsof (ALSU_cv.Bit_wise) && binsof(
            A_cp.A_data_walkingones[3'b100]
        ) && binsof (B_cp.B_data_zero) ;
        bins sixth_zero = binsof (ALSU_cv.Bit_wise) && binsof(
            B_cp.B_data_walkingones[3'b001]
        ) && binsof (A_cp.A_data_zero) ;
        bins sixth_one = binsof (ALSU_cv.Bit_wise) && binsof(
            B_cp.B_data_walkingones[3'b010]
        ) && binsof (A_cp.A_data_zero) ;
        bins sixth_two = binsof (ALSU_cv.Bit_wise) && binsof(
            B_cp.B_data_walkingones[3'b100]
        ) && binsof (A_cp.A_data_zero) ;
        option.cross_auto_bin_max = 0;
      }
      cross ALSU_cv, reduction_A_cv, reduction_B_cv{
        bins invalid_reduction_A = binsof(ALSU_cv.non_reduction) && binsof(reduction_A_cv.red_op_A_1);
        bins invalid_reduction_B = binsof(ALSU_cv.non_reduction) && binsof(reduction_B_cv.red_op_B_1);
        option.cross_auto_bin_max = 0;
      }
    endgroup : cvr_gp
    function new();
      cvr_gp = new;
    endfunction
    task sample ();
      if (~(rst || bypass_A || bypass_B)) begin
        cvr_gp.sample;
      end
    endtask
  endclass  //

endpackage
