module buggy ();
  logic clk;
  logic reset;
  logic write;
  logic [15:0] data_in;
  logic [15:0] data_out, expected_reset, expected_write, expected_read;
  string k;
  int false_count;
  typedef enum logic [2:0] {
    adc0_reg,
    adc1_reg,
    temp_sensor0_reg,
    temp_sensor1_reg,
    analog_test,
    digital_test,
    amp_gain,
    digital_config
  } register;
  register address;
  config_reg DUT (
      clk,
      reset,
      write,
      data_in,
      address,
      data_out
  );
  logic [15:0] reset_assoc[string];
  logic [15:0] write_assoc[string];
  initial begin
    reset_assoc["adc0_reg"] = 16'hFFFF;
    reset_assoc["adc1_reg"] = 16'h0;
    reset_assoc["temp_sensor0_reg"] = 16'h0;
    reset_assoc["temp_sensor1_reg"] = 16'h0;
    reset_assoc["analog_test"] = 16'hABCD;
    reset_assoc["digital_test"] = 16'h0;
    reset_assoc["amp_gain"] = 16'h0;
    reset_assoc["digital_config"] = 16'h1;
  end
  initial begin
    clk = 0;
    forever #5 clk = ~clk;
  end
  task reset_task();
    reset = 1;
    for (
        register i = address.first(); i <= address.last(); i = i.next()
    ) begin  //checking for reset
      address = i;
      k = i.name();
      expected_reset = reset_assoc[k];
      check_reset;
      if (i == address.last()) break;
    end
  endtask
  task write_task();
    write = 1;
    for (
        register j = address.first(); j <= address.last(); j = j.next()
    ) begin  //checking for write 
      address = j;
      k = j.name();
      expected_write = write_assoc[k];
      data_in = write_assoc[k];
      @(negedge clk);
      check_write;
      if (j == address.last()) break;
    end
  endtask
  task check_reset();
    @(negedge clk);
    if (data_out === expected_reset) begin
      $display("%s correct_reset expected=%h data_out=%h", k, expected_reset, data_out);

    end else begin
      $display("%s  false_Reset expected=%h data_out=%h", k, expected_reset, data_out);
      false_count = false_count + 1;
    end
  endtask
  task check_write();
    @(negedge clk);
    if (data_out === expected_write) begin
      $display("%s correct_write expected=%h data_out=%h", k, expected_write, data_out);

    end else begin
      $display("%s  false_write expected=%h data_out=%h", k, expected_write, data_out);
      false_count = false_count + 1;
    end
  endtask
  initial begin
    write = 0;
    data_in = 0;
    address = adc0_reg;
    expected_reset = 0;
    reset = 0;
    false_count = 0;
    reset_task;  //reset task 1
    reset = 0;
    write_assoc["adc0_reg"] = $random;
    write_assoc["adc1_reg"] = $random;
    write_assoc["temp_sensor0_reg"] = $random;
    write_assoc["temp_sensor1_reg"] = $random;
    write_assoc["analog_test"] = $random;
    write_assoc["digital_test"] = $random;
    write_assoc["amp_gain"] = $random;
    write_assoc["digital_config"] = $random;
    write_task;  //writing task
    write = 0;
    reset_task;  //reseting task2
    reset = 0;
    write_assoc["adc0_reg"] = $random;
    write_assoc["adc1_reg"] = $random;
    write_assoc["temp_sensor0_reg"] = $random;
    write_assoc["temp_sensor1_reg"] = $random;
    write_assoc["analog_test"] = $random;
    write_assoc["digital_test"] = $random;
    write_assoc["amp_gain"] = $random;
    write_assoc["digital_config"] = $random;
    write_task;  //write task 2
    write = 0;
    reset_task;  //reset task 3
    reset = 0;
    write_assoc["adc0_reg"] = $random;
    write_assoc["adc1_reg"] = $random;
    write_assoc["temp_sensor0_reg"] = $random;
    write_assoc["temp_sensor1_reg"] = $random;
    write_assoc["analog_test"] = $random;
    write_assoc["digital_test"] = $random;
    write_assoc["amp_gain"] = $random;
    write_assoc["digital_config"] = $random;
    write_task;  //write task 3

    $display(false_count);
    $stop;
  end
endmodule
