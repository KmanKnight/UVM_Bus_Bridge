# E1.06 (Test)Bench Warmers

## AHB-to-APB Bridge — UVM Verification Environment

A SystemVerilog/UVM testbench that verifies an **AHB-to-APB bridge** (`ahb_apb_bridge`) using Xilinx Vivado's XSim simulator. The environment combines constrained-random stimulus, a reference model and scoreboard, a UVM register model (RAL), SystemVerilog assertions (SVA) and functional coverage, all tracked against a cross-referenced test plan (XTP).

---

## Table of Contents

1. [Project Overview](#project-overview)
2. [Block Diagram](#block-diagram)
3. [Design Under Test](#design-under-test)
4. [Testbench Architecture](#testbench-architecture)
5. [Directory Structure](#directory-structure)
6. [Prerequisites](#prerequisites)
7. [Compile Order](#compile-order)
8. [Running in Vivado (GUI)](#running-in-vivado-gui)
9. [Running with the Makefile](#running-with-the-makefile)
10. [Test List](#test-list)
11. [Verification Plan (XTP)](#verification-plan-xtp)
12. [Coverage](#coverage)
13. [Results](#results)
14. [Team](#team)

---

## Project Overview

The bridge translates transactions from an **AHB** host (the high-performance system bus) into **APB** transactions (the low-power peripheral bus). It captures a valid AHB request, drives the matching APB SETUP/ACCESS handshake, waits on `PREADY`, and returns read data or an error response to the AHB side.

Our job was to **verify** the bridge, not to design it. The main goals were:

- **Datapath correctness:** `PADDR`/`PWRITE`/`PWDATA` match the captured `HADDR`/`HWRITE`/`HWDATA`, and `HRDATA` returns `PRDATA`.
- **Protocol compliance:** correct APB SETUP → ACCESS sequencing, wait-state handling (`PREADY` low), and AHB `HREADY_OUT`/`HRESP` behavior.
- **Multi-beat transfers:** NONSEQ/SEQ sequences up to 16 beats, back-to-back transfers.
- **Error handling:** address errors, APB target errors (`PSLVERR`), and timeout errors, including how they are logged in the status and error registers.
- **Control/status registers:** reset values, R/W, read-only, and write-1-to-clear behavior, plus soft reset.
- **Reset behavior:** hard reset, soft reset, and resets in the middle of a transfer.

---

## Block Diagram

![Overall Block Diagram](img/TLD.png)

*Figure 1: Top-level testbench and DUT block diagram.*

<details>
<summary>Text sketch of the environment (for reference while the diagram is being made)</summary>

```
                         ┌────────────────────────── uvm_test (e.g. lib_test) ──────────────────────────┐
                         │                                                                               │
                         │   ┌───────────────────────────── bridge_env ─────────────────────────────┐   │
                         │   │                                                                      │   │
                         │   │  ┌──── ahb_agent (active) ───┐         ┌──── apb_agent (passive) ──┐ │   │
                         │   │  │ sequencer → driver        │         │ monitor     responder     │ │   │
                         │   │  │             monitor ──┐   │         │   │                       │ │   │
                         │   │  └───────────────────────┼───┘         └───┼───────────────────────┘ │   │
                         │   │        ▲ RAL adapter     │                 │                         │   │
                         │   │  bridge_reg_block        ▼                 ▼                         │   │
                         │   │                  reference model ──► scoreboard ◄── actual           │   │
                         │   │                          coverage collector                          │   │
                         │   └──────────────────────────────────────────────────────────────────────┘   │
                         └───────────────────────────────────────────────────────────────────────────────┘
                                       │ ahb_if                                       │ apb_if
                                       ▼                                              ▼
                              ┌─────────────────────────── ahb_apb_bridge (DUT) ───────────────────────────┐
                              │  Request capture │ FSM (IDLE/APB_SETUP/APB_ACCESS) │ Error/timeout │ Regs │
                              └────────────────────────────────────────────────────────────────────────────┘
                                             ▲ bridge_reg_if (internal probes)  ▲ SVA checker (bind)
```

</details>

---

## Design Under Test

**Module:** `ahb_apb_bridge` (in `design/`)

### Interfaces

| Side | Signals |
|---|---|
| AHB (host) inputs | `HCLK`, `HRESETn`, `HSEL`, `HREADY_IN`, `HWRITE`, `HTRANS[1:0]`, `HSIZE[2:0]`, `HBURST[2:0]`, `HADDR[31:0]`, `HWDATA[31:0]` |
| AHB (host) outputs | `HREADY_OUT`, `HRESP`, `HRDATA[31:0]` |
| APB (peripheral) outputs | `PRESETn`, `PSEL`, `PENABLE`, `PWRITE`, `PADDR[31:0]`, `PWDATA[31:0]` |
| APB (peripheral) inputs | `PREADY`, `PSLVERR`, `PRDATA[31:0]` |

### Bridge FSM

| State | Behavior |
|---|---|
| `IDLE` | `HREADY_OUT` high; waits for a valid AHB request (`HSEL`, `HREADY_IN`, `HTRANS` = NONSEQ/SEQ). |
| `APB_SETUP` | Captured address/data/direction driven onto APB; `PSEL` = 1, `PENABLE` = 0. |
| `APB_ACCESS` | `PENABLE` = 1; holds all APB signals stable until `PREADY` = 1, then completes. |

### Register Map

Registers are accessed directly through the AHB port (they don't generate APB traffic). Valid APB address space is `0x000`–`0xFFF`.

| Address | Register | Key fields |
|---|---|---|
| `0xF00` | **CTRL** | `[7] TIMEOUT_EN`, `[6:4] TIMEOUT_VAL`, `[3] ERR_INT_EN`, `[1] SOFT_RST` (self-clearing), `[0] ENABLE` |
| `0xF04` | **STATUS** | `[7] ERR_INT`, `[6] TIMEOUT_ERR`, `[5] PSLVERR`, `[4] ADDR_ERR` (all W1C), `[1] BUSY`, `[0] READY` (RO) |
| `0xF08` | **ERROR_ADDR** | Address of the transfer that last errored (RO) |
| `0xF0C` | **ERROR_INFO** | `[7:4] BEAT`, `[2] DIR`, `[1:0] CLASS` (RO) |

### DUT Variants

There are two folders of DUT versions. **The one that gets compiled is set in `filelist.f`** (currently `design/DUT_111_2.sv`, the clean version). To verify a different version, change that one line.

**`design/`**: the versions used in the Vivado project.

| File | Mutations |
|---|---|
| `DUT_111_2.sv` | **None.** Clean reference DUT (all fixes applied) |
| `DUT_001.sv` | Mix of mutations (M3 fixed) |
| `DUT_001_1.sv` | Mix of mutations (M3 and one discovered bug fixed) |
| `DUT_Bridge.sv` | **Fully mutated** (M1, M2, M3 and the timeout-threshold bug) |

**`Mutated DUTs/`**: one file for every combination of the three mutations. Each digit in `DUT_xyz` says whether that fix is in the file (`1` = fixed, `0` = mutation still there).

| Digit | Mutation | Fixed code |
|---|---|---|
| 1st (`1xx`) | **M1: Reset request gating** | `request_valid` includes `HRESETn` |
| 2nd (`x1x`) | **M2: Long sequential transfer** | FSM transition checks `!long_seq` |
| 3rd (`xx1`) | **M3: Soft reset during active transfer** | `soft_reset` no longer requires the FSM to be in IDLE |

So `DUT_000.sv` has all three mutations and `DUT_111.sv` has none. The details for each bug (symptom, root cause, fix, and which test found it) are in [`Mutated DUTs/Bug Log.xlsx`](Mutated%20DUTs/Bug%20Log.xlsx) and summarized under [Results](#results).

See [`design/Mirco-arch.md`](design/Mirco-arch.md) for the micro-architecture write-up.

---

## Testbench Architecture

| Component | File(s) | Role |
|---|---|---|
| **Top** | `tb/top/tb_top.sv` | Clock gen (10 ns period), interface instances, DUT hookup, `uvm_config_db` setup, SVA `bind`, `run_test()` |
| **AHB agent** (active) | `tb/agents/ahb/` | Sequencer, driver and monitor for the AHB host side |
| **APB agent** (passive + responder) | `tb/agents/apb/` | Monitor, plus a responder that models the APB peripheral (`PREADY` stalls, `PSLVERR`, `PRDATA`) |
| **Reference model** | `tb/env/bridge_reference_model.sv` | Predicts expected AHB/APB behavior from observed AHB inputs and the RAL mirror |
| **Scoreboard** | `tb/env/bridge_scoreboard.sv` | Compares expected vs. actual AHB and APB transactions |
| **Coverage** | `tb/env/coverage.sv` | Covergroups: `ahb_cg`, `apb_cg`, `reg_cg`, `ahb_reg_cross_cg`, `apb_reg_cross_cg` |
| **RAL** | `tb/ral/` | `bridge_reg_block` modeling CTRL/STATUS/ERROR_ADDR/ERROR_INFO with an `ahb_reg_adapter` |
| **Register probe IF** | `tb/env/reg_if.sv` | `bridge_reg_if` that brings internal DUT registers and FSM state into the TB |
| **Assertions** | `tb/assertions/assertions.sv` | SVA checker module bound to `top` (protocol, datapath, register and error rules) |
| **Sequences** | `tb/seq/` | Stimulus sequences plus `bridge_seq_lib` (a UVM sequence library) |
| **Tests** | `tb/tests/` | One test class per scenario, plus `lib_test` that runs the sequence library at random |

See [Compile Order](#compile-order) for the exact source order used in Vivado.

---

## Directory Structure

Generated output (`sim_out/`, `run_*/`, `xsim.dir/`, `*.log`, `*.jou`, `*.pb`, `hs_err_*`) is left out of this tree.

```
UVM_Design/
├── Makefile                      # Command-line compile / run / regression / coverage flow
├── filelist.f                    # Source list for xvlog (selects which DUT is compiled)
├── README.md
├── Mirco-arch.md                 # Bridge micro-architecture notes
├── .gitignore
│
├── img/
│   └── TLD.png                   # Top-level block diagram
│
├── design/                       # DUT RTL
│   ├── DUT_Bridge.sv             # Fully mutated
│   ├── DUT_001.sv                # Mix of mutations
│   ├── DUT_001_1.sv              # Mix of mutations
│   ├── DUT_111_2.sv              # No mutations (active in filelist.f)
│   └── Mirco-arch.md
│
├── Mutated DUTs/                 # Every combination of the 3 mutations (see DUT Variants)
│   ├── DUT_000.sv                # All 3 mutations
│   ├── DUT_001.sv
│   ├── DUT_010.sv
│   ├── DUT_011.sv
│   ├── DUT_100.sv
│   ├── DUT_101.sv
│   ├── DUT_110.sv
│   ├── DUT_111.sv                # No mutations
│   └── Bug Log.xlsx              # Symptom, root cause, fix and detecting test for each bug
│
├── tb/                           # UVM testbench
│   ├── top/
│   │   └── tb_top.sv             # module "top"
│   ├── agents/
│   │   ├── ahb/
│   │   │   ├── ahb_pkg.sv
│   │   │   ├── ahb_if.sv
│   │   │   ├── ahb_agent.sv
│   │   │   ├── ahb_driver.sv
│   │   │   └── ahb_monitor.sv
│   │   └── apb/
│   │       ├── apb_pkg.sv
│   │       ├── apb_if.sv
│   │       ├── apb_agent.sv
│   │       ├── apb_monitor.sv
│   │       ├── apb_responder.sv  # Models the APB peripheral
│   │       └── apb_seq_item.sv
│   ├── env/
│   │   ├── env_pkg.sv
│   │   ├── bridge_env.sv
│   │   ├── bridge_reference_model.sv
│   │   ├── bridge_reference_model_rewrite.sv
│   │   ├── bridge_scoreboard.sv
│   │   ├── coverage.sv
│   │   └── reg_if.sv
│   ├── ral/
│   │   ├── ral_pkg.sv
│   │   ├── bridge_regs.sv
│   │   ├── bridge_reg_block.sv
│   │   └── ahb_reg_adapter.sv
│   ├── seq/
│   │   ├── seq_pkg.sv
│   │   ├── ahb_seq_item.sv
│   │   ├── ahb_sequencer.sv
│   │   ├── base_seq.sv
│   │   ├── bridge_seq_lib.sv     # UVM sequence library
│   │   └── *_seq.sv              # Stimulus sequences
│   ├── tests/
│   │   ├── test_pkg.sv
│   │   ├── lib_test.sv           # Runs the sequence library
│   │   ├── reg_base_test.sv      # Base class for RAL tests
│   │   ├── *_test.sv             # Test classes
│   │   └── *_seq.sv              # Test-local sequences
│   ├── assertions/
│   │   └── assertions.sv         # SVA checker (bound into top)
│   └── waveform_configs/
│       └── EBB_WAVE_CONFIG.wcfg  # Saved Vivado waveform layout
│
├── XTP/                          # Cross-referenced Test Plan
│   ├── XTP_v0.csv
│   ├── XTP_v1.csv
│   ├── XTP_v2.csv                # Current test plan
│   ├── XTP_v2_results.csv        # Plan with PASS/FAIL/NOT RUN state filled in
│   ├── run_xtp_regression.tcl    # Vivado Tcl script that runs lib_test and updates XTP state
│   └── xtp_regression_summary.txt
│
└── smoke_tests/                  # Early tool bring-up (randomization, coverage, SVA) on a simple FIFO
```

---

## Prerequisites

- **AMD/Xilinx Vivado** with XSim (developed on Vivado 2025.2 – 2026.1). UVM 1.2 comes with Vivado (`-L uvm`).
- **For the Makefile flow on Windows:** Git Bash (or another bash shell) with `make`. The Makefile uses bash features (`$RANDOM`, `seq`, `timeout`, `find`, `grep`).
- Vivado's `bin` directory on your `PATH` so that `xvlog`, `xelab`, `xsim` and `xcrg` can be found.

---

## Compile Order

Packages have to be compiled before anything that imports them, so the order matters. In Vivado, set it under **Sources → Compile Order** (switch the hierarchy update to *Manual* and drag files into place, or use `reorder_files`).

**Compiled sources**, in order:

| # | File | Notes |
|---|---|---|
| 1 | `seq_pkg.sv` | |
| 2 | `apb_pkg.sv` | |
| 3 | `ahb_pkg.sv` | |
| 4 | `ral_pkg.sv` | |
| 5 | `env_pkg.sv` | |
| 6 | `test_pkg.sv` | |
| 7 | `reg_if.sv` | |
| 8 | `apb_if.sv` | |
| 9 | `ahb_if.sv` | |
| 10 | `DUT_Bridge.sv` | *disabled* |
| 11 | `DUT_111_2.sv` | **active DUT** |
| 12 | `DUT_001_1.sv` | *disabled* |
| 13 | `DUT_001.sv` | *disabled* |
| 14 | `tb_top.sv` | top module `top` |
| 15 | `assertions.sv` | |

**Included files.** These are pulled in by the packages with `` `include ``, so they aren't compiled separately. They appear in Vivado in this order:

| # | File(s) |
|---|---|
| 16 | `coverage.sv` |
| 17 | `bridge_reference_model_rewrite.sv` |
| 18 | `bridge_reg_block.sv` |
| 19 | `bridge_regs.sv` |
| 20 | `bridge_reference_model.sv` |
| 21 | `bridge_scoreboard.sv` |
| 22 | `bridge_env.sv` |
| 23 | `bridge_seq_lib.sv` |
| 24 | `*_test.sv` (all test classes) |
| 25 | `*_seq.sv` (all sequences) |
| 26 | `ahb_driver.sv` |
| 27 | `ahb_monitor.sv` |
| 28 | `ahb_agent.sv` |
| 29 | `ahb_sequencer.sv` |
| 30 | `ahb_seq_item.sv` |
| 31 | `apb_monitor.sv` |
| 32 | `apb_agent.sv` |
| 33 | `apb_responder.sv` |
| 34 | `apb_seq_item.sv` |
| 35 | `ahb_reg_adapter.sv` |

> Only **one** DUT file should be enabled at a time. To change DUTs, right-click a file → **Enable/Disable File**. The Makefile flow follows this same package order through `filelist.f`.

---

## Running in Vivado (GUI)

### 1. Create the project

1. **File → Project → New…** → *RTL Project* → check *Do not specify sources at this time*. Pick any part.
2. **Add Sources → Add or create simulation sources** and add:
   - Everything under `tb/` (enable *Scan and add RTL include files into project* / add sub-directories).
   - **One** DUT file from `design/` (the same one listed in `filelist.f`, e.g. `DUT_111_2.sv`).
3. In **Sources → Simulation Sources**, right-click `top` → **Set as Top**, then arrange the files to match the [Compile Order](#compile-order).
4. In **Tools → Settings → Simulation** (for `sim_1`), set:
   - **Compilation → `xsim.compile.xvlog.more_options`:** `-L uvm`
   - **Elaboration → `xsim.elaborate.xelab.more_options`:** `-L uvm --relax`
   - **Simulation → `xsim.simulate.runtime`:** `all`
   - **Simulation → `xsim.simulate.xsim.more_options`:** `-testplusarg UVM_TESTNAME=<test_name>` *(optional; see below)*

   Or, from the Tcl Console:
   ```tcl
   set_property -name {xsim.compile.xvlog.more_options}   -value {-L uvm} -objects [get_filesets sim_1]
   set_property -name {xsim.elaborate.xelab.more_options} -value {-L uvm --relax} -objects [get_filesets sim_1]
   set_property -name {xsim.simulate.runtime}             -value {all} -objects [get_filesets sim_1]
   ```

### 2. Pick a test

`tb_top.sv` has one commented-out `run_test("<test_name>")` line per test, and ends with a plain `run_test();`. Keep **only one** `run_test` call active:

- **By name in the code:** uncomment the line for the test you want (and comment out the plain `run_test();`).
- **At runtime (recommended):** leave only `run_test();` active and pass the test name as a plusarg. This is also how the Makefile picks tests.
  ```tcl
  set_property -name {xsim.simulate.xsim.more_options} -value {-testplusarg UVM_TESTNAME=single_write_test} -objects [get_filesets sim_1]
  ```

### 3. Set a seed (optional)

```tcl
set_property -name {xsim.simulate.xsim.more_options} -value {-sv_seed 685249580} -objects [get_filesets sim_1]
```

### 4. Run

**Flow Navigator → Simulation → Run Behavioral Simulation.** To get the team's saved waveform layout, use **File → Simulation Waveform → Open Configuration…** → `tb/waveform_configs/EBB_WAVE_CONFIG.wcfg`.

The UVM report summary at the end of the Tcl Console shows `UVM_ERROR` / `UVM_FATAL` counts. A test **passes** when both are `0`.

### 5. Run the XTP regression (updates the test plan)

With the project open, in the Vivado Tcl Console:

```tcl
source C:/path/to/UVM_Design/XTP/run_xtp_regression.tcl
```

This runs `lib_test`, reads the log for assertion IDs and `XTP_LINK:` markers, and writes `XTP/XTP_v2_results.csv` and `XTP/xtp_regression_summary.txt`. The input `XTP_v2.csv` is never overwritten.

---

## Running with the Makefile

The Makefile drives XSim from the command line: it compiles once, runs each test/seed pair in its own folder, then merges coverage.

### 1. One-time setup (Git Bash on Windows)

Open Git Bash in the project directory and add Vivado to your `PATH` (change the path to match your install):

```bash
echo 'export PATH="$PATH:/c/AMDDesignTools/<version>/Vivado/bin"' >> ~/.bashrc
# or
echo 'export PATH="$PATH:/c/Xilinx/2026.1/Vivado/bin"' >> ~/.bashrc

source ~/.bashrc
which xvlog xelab xsim xcrg    # check that the tools are found
```

### 2. Commands

| Command | What it does |
|---|---|
| `make` / `make regress` | Compiles, then runs **every test in `TESTS` × `NUM_SEEDS` random seeds**, then prints a summary and merges coverage |
| `make regress -j8` | Same, with 8 simulations running in parallel |
| `make regress NUM_SEEDS=10` | Regression with 10 seeds per test (quicker run) |
| `make run` | Lists available tests (`*` marks tests in the regression list) |
| `make run TEST=single_write_test` | Runs one test with a random seed |
| `make run TEST=single_write_test SEED=12345` | Runs one test with a fixed seed (to reproduce a failure) |
| `make compile` | Compiles and elaborates only (`xvlog` + `xelab` → snapshot `sim_snapshot`) |
| `make summary` | Rebuilds the PASS/FAIL summary for the latest run |
| `make coverage` | Re-merges functional coverage for the latest run without re-simulating |
| `make summary RUN_ID=20261202_150502` | Summary/coverage for an older run |
| `make clean` | Deletes `sim_out/`, `xsim.dir/`, and top-level `*.log`, `*.jou`, `*.pb` |

`make sim` works the same as `make run`.

### 3. Variables

| Variable | Default | Description |
|---|---|---|
| `TEST` | *(none)* | UVM test name for `make run` |
| `SEED` | random | `--sv_seed` value for `make run` |
| `NUM_SEEDS` | `50` | Random seeds per test in `make regress` |
| `RUN_ID` | timestamp | Output folder ID (`sim_out/run_<RUN_ID>`) |
| `TOP_TB` | `top` | Top-level module to elaborate |

### 4. Output layout

```
sim_out/
├── LATEST                          # RUN_ID of the latest run
├── compile/                        # compile.log, elaborate.log, xsim.dir snapshot
└── run_<YYYYMMDD_HHMMSS>/
    ├── summary.txt                 # PASS/FAIL list + totals
    ├── runs/<test>_seed<N>/
    │   ├── sim.log                 # Full UVM log for this run
    │   ├── args.f                  # Exact xsim arguments (UVM_TESTNAME, seed)
    │   └── cov_report/functionalCoverageReport/dashboard.html
    └── coverage/
        ├── db/                     # One coverage database per run
        ├── xcrg.log                # Merge log
        └── report/functionalCoverageReport/dashboard.html   # ← merged coverage report
```

**Pass/fail rule:** a run passes when its `sim.log` contains both `UVM_ERROR :    0` and `UVM_FATAL :    0`. Each regression run has a 600-second timeout.

---

## Test List

All 16 tests below are in the Makefile regression list (`TESTS`).

| Test | Scenario |
|---|---|
| `init_reset_test` | Reset during idle sets the reset values; a following transfer completes normally |
| `register_transfer_test` | AHB reads/writes to CTRL/STATUS/ERROR_ADDR/ERROR_INFO (`0xF00`–`0xF0C`) |
| `soft_reset_test` | `CTRL.SOFT_RST` clears STATUS/error registers and returns the FSM to IDLE |
| `soft_reset_mid_transfer_test` | `CTRL.SOFT_RST` during a transfer; in-flight beats are abandoned and the FSM returns to IDLE (caught M3) |
| `single_write_test` | One AHB write becomes one APB write |
| `single_read_test` | One AHB read becomes one APB read; `HRDATA` = `PRDATA` |
| `multi_transfer_test` | Multi-beat NONSEQ → SEQ bursts and back-to-back transfers |
| `stall_transfer_test` | APB `PREADY` held low; bridge holds signals and `HREADY_OUT` |
| `multi_reset_test` | Several consecutive resets |
| `mid_reset_test` | Hard reset in the middle of a transfer |
| `address_error_test` | Access outside the valid address space → address error |
| `target_error_init_test` | APB `PSLVERR` → `HRESP` error and error registers updated |
| `timeout_error_init_test` | Timeout error when `PREADY` stays low too long |
| `timeout_stall_test` | Stall that interacts with `TIMEOUT_EN` / `TIMEOUT_VAL` |
| `mid_beat_en_test` | `CTRL.ENABLE` toggled in the middle of a burst |
| `write_read_read_stall_test` | Write, then two reads with APB stalls |

**Other tests** (in `tb/tests`, not in the regression list): `lib_test` (runs the sequence library in random order).

---

## Verification Plan (XTP)

The cross-referenced test plan is in [`XTP/XTP_v2.csv`](XTP/XTP_v2.csv). Each row links a **spec section** to a **test or assertion** (`Link`), the **coverage bins** that show it was exercised, an **owner**, and the expected behavior. Categories are *Bringup/Init*, *Connectivity*, *Register Access*, *Main Datapath*, *Protocol* and *Error Handling*.

`run_xtp_regression.tcl` fills in the `State` column automatically:
- **Assertion links:** PASS if a clean `lib_test` run reports no failure for that SVA ID.
- **Stimulus links:** PASS only if an `XTP_LINK: <link>` marker was printed during a clean run; otherwise NOT RUN.

Latest XTP summary (`XTP/xtp_regression_summary.txt`): **37 Passed, 1 Failed, 4 Not Run** (the failure was `assert_htrans_state_order`).

> Note: a PASS on an assertion means no failure was reported. It does not prove the assertion's antecedent ever fired.

---

## Coverage

Functional coverage is collected in `tb/env/coverage.sv`:

| Covergroup | Covers |
|---|---|
| `ahb_cg` | `HWRITE`, `HTRANS`, `HSEL`, `HREADY_IN`/`HREADY_OUT`, `HRESP`, transfer size × burst crosses |
| `apb_cg` | `PWRITE`, `PSEL` × `PENABLE`, `PREADY`, `PSLVERR` |
| `reg_cg` | CTRL / STATUS / ERROR_INFO fields, `BUSY` × `READY`, soft reset |
| `ahb_reg_cross_cg` | AHB activity crossed with register state (e.g., `ENABLE` × write, reset × ready) |
| `apb_reg_cross_cg` | APB activity crossed with register state (e.g., `ENABLE` × `PSEL`) |

After `make regress`, open the merged report:
`sim_out/run_<RUN_ID>/coverage/report/functionalCoverageReport/dashboard.html`

---

## Results

### Regression

Latest **completed** regression: `sim_out/run_20261203_080157`, run on the clean DUT (`DUT_111_2.sv`), 15 tests × 2 seeds.

| Metric | Value |
|---|---|
| Total runs | 30 |
| Pass / Fail | **24 / 6** |
| Merged functional coverage | **98.72%** |

| Result | Tests |
|---|---|
| ✅ Pass (all seeds) | `init_reset`, `register_transfer`, `single_write`, `single_read`, `multi_transfer`, `stall_transfer`, `multi_reset`, `mid_reset`, `address_error`, `timeout_stall`, `mid_beat_en`, `write_read_read_stall` |
| ❌ Fail (all seeds) | `soft_reset`, `target_error_init`, `timeout_error_init` |

Coverage by covergroup (same run):

| Covergroup | Score |
|---|---|
| `ahb_cg` | 100% |
| `apb_cg` | 100% |
| `reg_cg` | 96.36% |
| `ahb_reg_cross_cg` | 97.22% |
| `apb_reg_cross_cg` | 100% |

> A full 50-seed regression (`sim_out/run_20261203_085158`) has been started but has no summary yet. Run `make summary` and `make coverage` once it finishes, then update the tables above.

### Bugs Found

From [`Mutated DUTs/Bug Log.xlsx`](Mutated%20DUTs/Bug%20Log.xlsx):

| Bug | Symptom | Root cause | Found by |
|---|---|---|---|
| **M1: Reset request gating** | `HRESP` asserts during hardware reset when an invalid active AHB request is present | `request_valid` did not include `HRESETn` | Not detected by the current UVM tests (targeted by XTP-27) |
| **M2: Long sequential transfer** | A 17th SEQ beat can start an APB transfer using previously captured data | FSM transition did not check `long_seq` | Not detected by the current UVM tests (targeted by XTP-40) |
| **M3: Soft reset during active transfer** | Soft reset ignored while an APB transfer is in progress | Soft-reset detection required the FSM to be in IDLE | ✅ `soft_reset_mid_transfer` (XTP-8) |
| **Unintentional: Timeout threshold** | Timeout fires two counts later than specified | `timeout_last` used `2'b11` instead of `2'b01` | ✅ RTL/specification review |

**Mutations detected by tests: 1 of 3.** One extra, unintended bug was found by review.

## Team

**E1.06 (Test)Bench Warmers**

| Member | Main areas |
|---|---|
| Karsten Salinas | Source Side Agent, Regression, Sequence Library |
| Luther Silva | Peripheral Side Agent, Register Abstraction Layer |
| Steven Main | Checking, Coverage, Assertions |
| Trey Fields | Register-Transfer Level Device Under Test |

---

### Additional Docs

- [`Mirco-arch.md`](Mirco-arch.md): bridge micro-architecture
- [`Mutated DUTs/Bug Log.xlsx`](Mutated%20DUTs/Bug%20Log.xlsx): bug log for the mutations
- [`smoke_tests/spec/spec_supplement--stevenm.md`](smoke_tests/spec/spec_supplement--stevenm.md): open spec questions and sponsor decisions
- [`AI_use_logs/`](AI_use_logs/): AI usage disclosure logs