class ff_sequence extends uvm_sequence #(ff_seq_item);
  `uvm_object_utils(ff_sequence)
  function new(string name = "ff_sequence");
    super.new(name);
  endfunction

  ff_seq_item tx;
  task body();
    tx = ff_seq_item::type_id::create("tx");
    tx.rand_mode(1);
    repeat(100) begin
      start_item(tx);
      if(!tx.randomize()) `uvm_fatal("SEQUENCE","Fatal create data");
      finish_item(tx);
    end
  endtask
endclass
