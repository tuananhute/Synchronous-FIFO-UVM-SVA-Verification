class ff_sequencer extends uvm_sequencer #(ff_seq_item);
  `uvm_component_utils(ff_sequencer)
  function new(string name = "ff_sequencer", uvm_component parent);
    super.new(name,parent);
  endfunction
endclass
