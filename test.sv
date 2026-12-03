class ff_test extends uvm_test;
  `uvm_component_utils(ff_test)
  function new(string name = "ff_test", uvm_component parent);
    super.new(name,parent);
  endfunction

  ff_enviroment env;
  virtual ff_intf vif;

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = ff_enviroment::type_id::create("env",this);
    if (!uvm_config_db#(virtual ff_intf)::get(this,"","vif",vif))
      `uvm_fatal("TEST","Cannot get virtual interface")
  endfunction

  function void end_of_elaboration_phase(uvm_phase phase);
    super.end_of_elaboration_phase(phase);
    uvm_top.print_topology();
  endfunction

  task run_phase(uvm_phase phase);
    ff_sequence random_seq;
    fill_drain_sequence fd_seq;

    phase.raise_objection(this);
      
    random_seq = ff_sequence::type_id::create("random_seq");
    fd_seq = fill_drain_sequence::type_id::create("fd_seq");

    random_seq.start(env.agt.sqr);
    fd_seq.start(env.agt.sqr);

    // Drive idle and allow the last non-overlapped assertion to finish.
    @(negedge vif.clk);
    vif.wr_en = 0;
    vif.rd_en = 0;
    vif.data_in = '0;
    @(posedge vif.clk);
    #2;
    phase.drop_objection(this);
  endtask
endclass
