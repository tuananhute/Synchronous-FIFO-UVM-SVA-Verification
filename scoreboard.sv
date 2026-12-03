class ff_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(ff_scoreboard)
  function new(string name = "ff_scoreboard", uvm_component parent);
    super.new(name,parent);
  endfunction

  uvm_analysis_imp #(ff_seq_item,ff_scoreboard) item_collected_export;

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    item_collected_export = new("item_collected_export",this);
  endfunction

  localparam DATA_WIDTH = 8;
  localparam DEPTH = 16;

  logic [DATA_WIDTH-1:0] queue[$];
  int num_sample = 0;
  int num_write = 0;
  int num_read = 0;

  function void write(ff_seq_item tx);
    logic [DATA_WIDTH-1:0] expected;
    int element_queue = 0;

    element_queue = queue.size();
    num_sample++;

    // READ
    if(tx.rd_en && (element_queue!=0)) begin
      expected = queue.pop_front();
      num_read++;

      if (tx.data_out == expected) begin
        `uvm_info("SCB",$sformatf("SUCCES READ: DATA_OUT = %0d EXP = %0d ",tx.data_out,expected),UVM_LOW)
      end
      else begin
        `uvm_error("SCB",$sformatf("ERROR READ: DATA_OUT = %0d",tx.data_out))
      end
    end

    // WRITE
    if(tx.wr_en && (element_queue < DEPTH)) begin
      queue.push_back(tx.data_in);
      num_write++;
      `uvm_info("SCB",$sformatf("SUCCES WRITE: DATA_IN = %0d  ",tx.data_in),UVM_LOW)
    end

    if(tx.full != (element_queue == DEPTH)) begin
      `uvm_error("SCB",$sformatf("ERROR FULL"))
    end

    if(tx.empty != (element_queue == 0)) begin
      `uvm_error("SCB",$sformatf("ERROR EMPTY"))
    end
  endfunction

  function void check_phase(uvm_phase phase);
    super.check_phase(phase);

    if (num_sample == 0)
      `uvm_error("SCB",$sformatf("ERROR NO SAMPLE DATA"))
    else if (num_read == 0)
      `uvm_error("SCB",$sformatf("ERROR NO RECEPT DATA"))
    else if (num_write == 0)
      `uvm_error("SCB",$sformatf("ERROR NO SEND DATA"))
    else
      `uvm_info("SCB",$sformatf("INFO: NUM_SAMPLE: %0d, NUM_READ: %0d, NUM_WRITE: %0d, ELEMENT_QUEUE: %0d",num_sample,num_read,num_write,queue.size()),UVM_LOW)
  endfunction
endclass
