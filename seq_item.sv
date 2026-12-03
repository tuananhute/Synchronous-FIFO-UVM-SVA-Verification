class ff_seq_item extends uvm_sequence_item;
  `uvm_object_utils(ff_seq_item)
  function new(string name = "ff_seq_item");
    super.new(name);
  endfunction

  localparam DATA_WIDTH = 8;
  rand bit wr_en;
  rand bit rd_en;
  rand bit [DATA_WIDTH-1:0] data_in;

  bit [DATA_WIDTH-1:0] data_out;
  bit full;
  bit empty;

  constraint c1 {
    {wr_en,rd_en} dist{
      2'b10 := 40,
      2'b01 := 40,
      2'b11 := 15,
      2'b00 := 5
    };
  }
endclass
