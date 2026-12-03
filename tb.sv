`timescale 1ns/1ps

// Interface declaration is outside the top-level module.
`include "interface.sv"

module tb;
  timeunit 1ns;
  timeprecision 1ps;

  import uvm_pkg::*;
  `include "uvm_macros.svh"

  `include "seq_item.sv"
  `include "sequence.sv"
  `include "fill_drain_sequence.sv"
  `include "sequencer.sv"
  `include "driver.sv"
  `include "monitor.sv"
  `include "agent.sv"
  `include "subscriber.sv"
  `include "scoreboard.sv"
  `include "environment.sv"
  `include "test.sv"

  logic clk;

  initial begin
    clk = 0;
  end

  always #5 clk = ~clk;

  ff_intf intf(.clk(clk));

  sync_fifo DUT (
    .clk(clk),
    .rst(intf.rst),
    .wr_en(intf.wr_en),
    .rd_en(intf.rd_en),
    .data_in(intf.data_in),
    .data_out(intf.data_out),
    .empty(intf.empty),
    .full(intf.full)
  );

  initial begin
    intf.rst = 1;
    intf.wr_en = 0;
    intf.rd_en = 0;
    intf.data_in = '0;

    repeat(2) @(posedge clk);
    @(negedge clk);
    intf.rst = 0;
  end

  initial begin
    uvm_config_db#(virtual ff_intf)::set(null,"*","vif",intf);
    run_test("ff_test");
  end
endmodule
