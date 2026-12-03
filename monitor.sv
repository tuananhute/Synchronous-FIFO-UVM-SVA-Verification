class ff_monitor extends uvm_monitor;
  `uvm_component_utils(ff_monitor)
  function new(string name = "ff_monitor", uvm_component parent);
    super.new(name,parent);
  endfunction

  uvm_analysis_port#(ff_seq_item)item_collected_port;

  virtual ff_intf intf;
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    item_collected_port = new("item_collected_port",this);
    if (!uvm_config_db#(virtual ff_intf)::get(this,"","vif",intf))
      `uvm_fatal("MONITOR","Fatal get interface");
  endfunction

  ff_seq_item tx;
  task run_phase(uvm_phase phase);
    forever begin
      @(posedge intf.clk);
      if (intf.rst) continue;
      tx = ff_seq_item::type_id::create("tx");
      tx.wr_en = intf.wr_en;
      tx.rd_en = intf.rd_en;
      tx.data_in = intf.data_in;
      tx.full = intf.full;
      tx.empty = intf.empty;
      #1;
      tx.data_out = intf.data_out;
      item_collected_port.write(tx);
    end
  endtask
endclass
