class ff_enviroment extends uvm_env;
  `uvm_component_utils(ff_enviroment)
  function new(string name = "ff_enviroment", uvm_component parent);
    super.new(name,parent);
  endfunction

  ff_subscriber sub;
  ff_agent agt;
  ff_scoreboard scb;

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    sub = ff_subscriber::type_id::create("sub", this);
    agt = ff_agent::type_id::create("agt",this);
    scb = ff_scoreboard::type_id::create("scb",this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    
    agt.mon.item_collected_port.connect(sub.analysis_export);
    agt.mon.item_collected_port.connect(scb.item_collected_export);
  endfunction
endclass
