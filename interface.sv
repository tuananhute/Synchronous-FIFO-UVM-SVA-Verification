interface ff_intf(input logic clk);
  localparam DATA_WIDTH = 8;
  logic rst;
  logic wr_en;
  logic rd_en;
  logic [DATA_WIDTH-1:0] data_in;
  logic [DATA_WIDTH-1:0] data_out;
  logic full;
  logic empty;
endinterface
