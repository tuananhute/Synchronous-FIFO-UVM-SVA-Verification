class ff_agent extends uvm_agent;
  `uvm_component_utils(ff_agent)
  function new(string name = "ff_agent", uvm_component parent);
    super.new(name,parent);
  endfunction

  ff_sequencer sqr;
  ff_driver drv;
  ff_monitor mon;

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    mon = ff_monitor::type_id::create("mon",this);
    if(is_active == UVM_ACTIVE) begin
      drv = ff_driver::type_id::create("drv",this);
      sqr = ff_sequencer::type_id::create("sqr",this);
    end
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if(is_active == UVM_ACTIVE)
      drv.seq_item_port.connect(sqr.seq_item_export);
  endfunction
endclass
