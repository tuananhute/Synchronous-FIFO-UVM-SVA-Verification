module sync_fifo #(
  parameter DATA_WIDTH = 8,
  parameter DEPTH      = 16
)(
  input  logic                  clk,
  input  logic                  rst,
  input  logic                  wr_en,
  input  logic                  rd_en,
  input  logic [DATA_WIDTH-1:0] data_in,
  output logic [DATA_WIDTH-1:0] data_out,
  output logic                  full,
  output logic                  empty
);

  localparam PTR_WIDTH   = (DEPTH > 1) ? $clog2(DEPTH) : 1;
  localparam COUNT_WIDTH = $clog2(DEPTH + 1);

  logic [PTR_WIDTH-1:0]   wr_ptr;
  logic [PTR_WIDTH-1:0]   rd_ptr;
  logic [COUNT_WIDTH-1:0] count;

  logic [DATA_WIDTH-1:0] mem [0:DEPTH-1];

  always_ff @(posedge clk) begin
    if (rst) begin
      wr_ptr   <= '0;
      rd_ptr   <= '0;
      count    <= '0;
      data_out <= '0;
    end
    else begin
      // Write
      if (wr_en && !full) begin
        mem[wr_ptr] <= data_in;
        wr_ptr      <= (wr_ptr == DEPTH-1) ? '0 : wr_ptr + 1'b1;
      end

      // Read
      if (rd_en && !empty) begin
        data_out <= mem[rd_ptr];
        rd_ptr   <= (rd_ptr == DEPTH-1) ? '0 : rd_ptr + 1'b1;
      end

      // Count control
      case ({wr_en && !full, rd_en && !empty})
        2'b10:   count <= count + 1'b1;
        2'b01:   count <= count - 1'b1;
        2'b11:   count <= count;
        default: count <= count;
      endcase
    end
  end

  assign empty = (count == 0);
  assign full  = (count == DEPTH);

  //==================================================
  // SVA
  //==================================================

  // 1. Successful write -> count increments
  property p_write_increments_count;
    @(posedge clk)
    disable iff (rst)
    (wr_en && !full && !(rd_en && !empty))
    |=> count == $past(count) + 1'b1;
  endproperty

  assert property (p_write_increments_count)
    else $error("Count did not increment after valid write");

  // 2. Successful read -> count decrements
  property p_read_decrements_count;
    @(posedge clk)
    disable iff (rst)
    (rd_en && !empty && !(wr_en && !full))
    |=> count == $past(count) - 1'b1;
  endproperty

  assert property (p_read_decrements_count)
    else $error("Count did not decrement after valid read");

  // 3. Simultaneous successful read/write -> count unchanged
  property p_simultaneous_count_stable;
    @(posedge clk)
    disable iff (rst)
    (wr_en && !full && rd_en && !empty)
    |=> count == $past(count);
  endproperty

  assert property (p_simultaneous_count_stable)
    else $error("Count changed during simultaneous read/write");

  // 4. No valid operation -> count unchanged
  property p_no_operation_count_stable;
    @(posedge clk)
    disable iff (rst)
    (!(wr_en && !full) && !(rd_en && !empty))
    |=> count == $past(count);
  endproperty

  assert property (p_no_operation_count_stable)
    else $error("Count changed without a valid operation");

  // 5. Almost full + write only -> full
  property p_almost_full_to_full;
    @(posedge clk)
    disable iff (rst)
    (count == DEPTH-1 && wr_en && !full &&
     !(rd_en && !empty))
    |=> full;
  endproperty

  assert property (p_almost_full_to_full)
    else $error("FIFO did not become full after writing at almost full");

  // 6. Almost empty + read only -> empty
  property p_almost_empty_to_empty;
    @(posedge clk)
    disable iff (rst)
    (count == 1 && rd_en && !empty &&
     !(wr_en && !full))
    |=> empty;
  endproperty

  assert property (p_almost_empty_to_empty)
    else $error("FIFO did not become empty after reading at almost empty");

  // 7. Full and empty must never be 1 simultaneously
  property p_not_full_and_empty;
    @(posedge clk)
    disable iff (rst)
    !(full && empty);
  endproperty

  assert property (p_not_full_and_empty)
    else $error("FIFO cannot be full and empty simultaneously");

  // 8. When full, write must not move write pointer
  property p_no_write_when_full;
    @(posedge clk)
    disable iff (rst)
    (full && wr_en)
    |=> $stable(wr_ptr);
  endproperty

  assert property (p_no_write_when_full)
    else $error("Write pointer changed while FIFO was full");

  // 9. When empty, read must not move read pointer
  property p_no_read_when_empty;
    @(posedge clk)
    disable iff (rst)
    (empty && rd_en)
    |=> $stable(rd_ptr);
  endproperty

  assert property (p_no_read_when_empty)
    else $error("Read pointer changed while FIFO was empty");

  // 10. Full must remain asserted until a valid read
  property p_full_held_without_read;
    @(posedge clk)
    disable iff (rst)
    (full && !(rd_en && !empty))
    |=> full;
  endproperty

  assert property (p_full_held_without_read)
    else $error("Full was deasserted without a valid read");

  // 11. Empty must remain asserted until a valid write
  property p_empty_held_without_write;
    @(posedge clk)
    disable iff (rst)
    (empty && !(wr_en && !full))
    |=> empty;
  endproperty

  assert property (p_empty_held_without_write)
    else $error("Empty was deasserted without a valid write");

  // 12. Reset must restore initial FIFO state
  property p_reset;
    @(posedge clk)
    rst
    |=> (wr_ptr == 0 &&
         rd_ptr == 0 &&
         count  == 0 &&
         data_out == 0 &&
         empty == 1 &&
         full  == 0);
  endproperty

  assert property (p_reset)
    else $error("FIFO did not reset correctly");

endmodule
