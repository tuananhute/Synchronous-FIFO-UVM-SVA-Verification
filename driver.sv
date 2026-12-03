class ff_driver extends uvm_driver#(ff_seq_item);
  `uvm_component_utils(ff_driver)
  function new(string name = "ff_driver", uvm_component parent);
    super.new(name,parent);
  endfunction

  virtual ff_intf intf;

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual ff_intf)::get(this,"","vif",intf))
      `uvm_fatal("DRIVER","Fatal get interface");
  endfunction

  ff_seq_item tx;

  task run_phase(uvm_phase phase);
    forever begin
      seq_item_port.get_next_item(tx);
      driver(tx);
      // Wait for DUT NBA update and monitor sampling before completing the item.
      @(posedge intf.clk);
      #2;
      seq_item_port.item_done();
    end
  endtask

  task driver(ff_seq_item tx);
    wait(intf.rst == 0);
    @(negedge intf.clk) begin
      intf.wr_en <= tx.wr_en;
      intf.rd_en <= tx.rd_en;
      intf.data_in <= tx.data_in;
    end
  endtask
endclass
