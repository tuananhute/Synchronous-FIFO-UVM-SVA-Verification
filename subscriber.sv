class ff_subscriber extends uvm_subscriber#(ff_seq_item);
  `uvm_component_utils(ff_subscriber)
  bit wr_en;
  bit rd_en;
  bit empty;
  bit full;
  
  covergroup ff_coverage;
    cp_wr_rd: coverpoint {wr_en,rd_en};
    cp_empty_full: coverpoint {empty,full}{
      illegal_bins empty_full_equal_1 ={2'b11};
    }
  endgroup
  

  
  function new(string name="ff_subscriber",uvm_component parent);
    super.new(name,parent);
    ff_coverage = new();
  endfunction
  
  function void write(ff_seq_item t);

    wr_en = t.wr_en;
    rd_en = t.rd_en;
    full  = t.full;
    empty = t.empty;

    ff_coverage.sample();

  endfunction
  
  
  function void report_phase(uvm_phase phase);
    super.report_phase(phase);
    `uvm_info("COVERAGE", $sformatf("WR/RD Coverage = %0.2f%%",
      ff_coverage.cp_wr_rd.get_coverage()), UVM_NONE)
    `uvm_info("COVERAGE", $sformatf("EMPTY/FULL Coverage = %0.2f%%",
      ff_coverage.cp_empty_full.get_coverage()), UVM_NONE)
  endfunction
endclass
