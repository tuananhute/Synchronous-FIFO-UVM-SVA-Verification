# Synchronous FIFO Design and Verification

**SystemVerilog | UVM | SVA | Functional Coverage | QuestaSim**

## 1. Project Overview

This project implements a synchronous First-In, First-Out (FIFO) buffer and verifies its behavior using a UVM testbench. The verification environment combines constrained-random stimulus, directed fill-and-drain testing, a queue-based reference scoreboard, SystemVerilog Assertions (SVA), and functional coverage.

The objective is to check FIFO data ordering, read/write control, full and empty status, and boundary behavior.

| Design parameter | Configuration |
| --- | --- |
| Data width | 8 bits |
| FIFO depth | 16 entries |
| Clock | Single clock, 10 ns period in the testbench |
| Reset | Active-high, synchronous |
| Read behavior | Registered output on a valid read |
| Pointer handling | Circular pointers with explicit wrap-around |

The RTL is parameterized. The supplied UVM testbench is configured for 8-bit data and a depth of 16. A write is accepted when `wr_en && !full`; a read is accepted when `rd_en && !empty`. At full, simultaneous requests accept only the read; at empty, they accept only the write. There is no empty-state data bypass.

## 2. UVM Verification Architecture

```mermaid
flowchart TD
    T[UVM Test] --> E[Environment]
    T --> Q[Random / Fill-Drain Sequence]
    E --> A[Active Agent]
    A --> SQ[Sequencer]
    A --> D[Driver]
    A --> M[Monitor]
    Q --> SQ --> D --> I[Virtual Interface]
    I --> DUT[Sync FIFO + 12 SVA]
    DUT --> I
    I --> M
    E --> SC[Scoreboard]
    E --> SUB[Subscriber]
    M -->|Analysis port| SC
    M -->|Analysis port| SUB
    SC --> R[Reference Queue / Data and Flag Checks]
    SUB --> C[Functional Coverage]
```

The sequencer passes transactions to the driver, which drives the FIFO inputs on the falling clock edge. The monitor captures requests and status flags at the rising edge, then samples the registered output after the DUT updates. The scoreboard uses a reference queue to predict data ordering and compares each valid read against the expected value. The subscriber collects functional coverage from monitored transactions.

## 3. Verification Plan

### 3.1 Constrained-random read/write sequence

The random sequence generates 100 transactions with randomized input data and the following relative operation weights:

| `wr_en` | `rd_en` | Operation | Weight |
| :---: | :---: | --- | ---: |
| 1 | 0 | Write request | 40 |
| 0 | 1 | Read request | 40 |
| 1 | 1 | Simultaneous read/write request | 15 |
| 0 | 0 | Idle | 5 |

The weights control the stimulus distribution, not the exact number of accepted reads or writes. The actual accepted operations depend on the FIFO state.

### 3.2 Directed fill-and-drain sequence

After the random sequence, the directed sequence uses `i = 1` through `79` to drive the following pattern:

| Stage | Operation | Requested cycles |
| --- | --- | ---: |
| 1 | Fill FIFO (including blocked writes when full) | 19 |
| 2 | Drain FIFO (including blocked reads when empty) | 20 |
| 3 | Fill FIFO again | 20 |
| 4 | Drain FIFO again | 20 |

This repeated fill/drain pattern exercises full and empty boundaries, blocked accesses and pointer wrap-around. Data is randomized for write transactions.

### 3.3 Assertion-based verification

The RTL contains 12 SVA properties:

| Assertion | Expected behavior |
| --- | --- |
| `p_write_increments_count` | Valid write only increments occupancy. |
| `p_read_decrements_count` | Valid read only decrements occupancy. |
| `p_simultaneous_count_stable` | Two accepted operations preserve occupancy. |
| `p_no_operation_count_stable` | No accepted operation preserves occupancy. |
| `p_almost_full_to_full` | Writing the last free entry asserts full. |
| `p_almost_empty_to_empty` | Reading the last entry asserts empty. |
| `p_not_full_and_empty` | Full and empty cannot both be asserted. |
| `p_no_write_when_full` | A blocked write does not advance the write pointer. |
| `p_no_read_when_empty` | A blocked read does not advance the read pointer. |
| `p_full_held_without_read` | Full stays asserted until an accepted read. |
| `p_empty_held_without_write` | Empty stays asserted until an accepted write. |
| `p_reset` | Reset restores pointers, occupancy, output and flags. |

## 4. Simulation Results

The following results are from the supplied QuestaSim screenshots. The reorganized repository has not yet been re-simulated. Figure 1 does not list a COVERAGE message ID, while Figure 4 contains coverage messages; the screenshots are therefore reported as supplied, without assuming they came from an identical reporting configuration.

### 4.1 UVM report summary

![Figure 1 — UVM report counts](images/01_uvm_summary.png)

*Figure 1. UVM report counts by severity and message ID.*

| Severity | Report count |
| --- | ---: |
| UVM_INFO | 171 |
| UVM_WARNING | 0 |
| UVM_ERROR | 0 |
| UVM_FATAL | 0 |

The UVM summary reports no warnings, errors or fatal messages. The scoreboard (`SCB`) produced 165 information messages, consistent with 82 successful write logs, 82 successful read logs and one final statistics report. `UVM_INFO` is a message count, not a transaction count. The summary does not by itself establish assertion coverage or prove that every SVA antecedent was exercised.

### 4.2 Directed fill-and-drain test

![Figure 2 — Directed fill and drain](images/02_fill_and_drain.png)

*Figure 2. Example scoreboard output during the repeated fill-and-drain sequence.*

The log shows a series of successful writes followed by successful reads. In the visible read samples, `DATA_OUT` matches `EXP`, including 32, 71, 129, 186, 182 and 27. This demonstrates correct read-data comparison in the displayed directed-test samples. The test pattern is designed to fill and drain the FIFO twice; the screenshot is an excerpt rather than a complete trace of every boundary transition.

### 4.3 Constrained-random read/write test

![Figure 3 — Random read and write](images/03_random_read_write.png)

*Figure 3. Example scoreboard output from the constrained-random sequence.*

The log contains interleaved write and read operations. Examples of matching actual and expected read data are 70, 2, 72, 114, 38 and 101. This demonstrates that the reference queue tracks the expected FIFO ordering while the request pattern changes.

### 4.4 Scoreboard statistics and functional coverage

![Figure 4 — Scoreboard statistics and functional coverage](images/04_functional_coverage.png)

*Figure 4. Final transaction statistics and functional coverage results.*

| Metric | Reported result |
| --- | ---: |
| Observed samples (`NUM_SAMPLE`) | 179 |
| Accepted writes (`NUM_WRITE`) | 82 |
| Accepted reads (`NUM_READ`) | 82 |
| Final reference queue occupancy (`ELEMENT_QUEUE`) | 0 |
| Write/read request coverage | 100.00% |
| Empty/full status coverage | 100.00% |

The 179 reported samples match the 100 random and 79 directed requests in the original test plan. The number of accepted reads and writes is equal, and the reference queue is empty at the end of the reported run. No read-data or flag mismatch was reported by UVM.

The subscriber contains two functional coverpoints:

| Coverpoint | Legal combinations | Reported coverage |
| --- | --- | ---: |
| `cp_wr_rd` (`{wr_en, rd_en}`) | `00`, `01`, `10`, `11` | 100% |
| `cp_empty_full` (`{empty, full}`) | `00`, `01`, `10` | 100% |

`11` is an illegal empty/full combination. The coverage values indicate that the legal bins of these two coverpoints were exercised in the reported simulation. They are **not** an assertion-coverage, cross-coverage, or RTL code-coverage result.

## 5. Conclusion

The supplied simulation results show successful FIFO read-data comparisons, no reported UVM errors, an empty reference queue at the end of the test, and 100% coverage for the read/write and empty/full coverpoints. These results support the expected operation of the FIFO in the tested 8-bit, 16-entry configuration under the exercised random and directed scenarios.

Further verification could include dedicated reset-during-traffic tests, additional FIFO depths (including non-power-of-two depths), data and state cross-coverage, and assertion coverage reporting.

## 6. Repository Structure

```text
.
├── sync_fifo.sv          # FIFO RTL and 12 assertions
├── tb.sv                 # Top module, UVM imports and class includes
├── interface.sv          # DUT interface
├── seq_item.sv           # Transaction and constraints
├── sequence.sv           # Random sequence
├── fill_drain_sequence.sv # Directed sequence
├── sequencer.sv
├── driver.sv
├── monitor.sv
├── agent.sv
├── subscriber.sv         # Functional coverage and reporting
├── scoreboard.sv         # Reference queue and checks
├── environment.sv
├── test.sv
├── files.f
├── run.do
├── images/               # Original simulation screenshots
└── README.md
```

## 7. Running the Simulation

Use QuestaSim or another simulator with SystemVerilog, UVM, SVA and functional coverage support. Make sure the simulator's UVM library and `uvm_macros.svh` include path are configured.

From the repository root, in the Questa transcript:

```tcl
do run.do
```

Only `sync_fifo.sv` and `tb.sv` are compiled directly. The interface is included outside the top module; the UVM imports, macro include and class includes are inside `module tb`. Do not compile the included class files separately.

### Source and result notes

The repository uses the latest supplied testbench, split into individual SystemVerilog files, and the previously supplied RTL with all 12 assertions. The original class names, random distribution, and 79-cycle directed loop are retained. Small scheduling adjustments allow the monitor to finish sampling before `item_done()` and allow the last pending assertion to be evaluated at an idle edge. Coverage reporting was restored in the subscriber, since the latest pasted source contains coverage collection but omits the report code shown in the screenshot. The additional idle sampling and scheduling adjustments may change the exact counts in a new run. No UVM-capable simulator was available in the packaging environment, so the screenshots are historical evidence, not new simulation results for this ZIP.
