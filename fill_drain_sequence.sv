class fill_drain_sequence extends uvm_sequence #(ff_seq_item);
  `uvm_object_utils(fill_drain_sequence)
  function new(string name = "fill_drain_sequence");
    super.new(name);
  endfunction

  ff_seq_item tx;
  task body();
    tx = ff_seq_item::type_id::create("tx");
    tx.rand_mode(0);
    tx.data_in.rand_mode(1);
    for(int i = 1;i < 80;i++) begin
      start_item(tx);
      if(!tx.randomize()) `uvm_fatal("SEQUENCE","Fatal create data");
      if(i < 20) begin
        tx.wr_en = 1;
        tx.rd_en = 0;
      end
      else if(i<40) begin
        tx.wr_en = 0;
        tx.rd_en = 1;
      end
      else if (i<60) begin
        tx.wr_en = 1;
        tx.rd_en = 0;
      end
      else begin
        tx.wr_en = 0;
        tx.rd_en = 1;
      end
      finish_item(tx);
    end
  endtask
endclass
