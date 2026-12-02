
# AI Accelerator: DFT & Diagnostic Fault Analysis

**Focus:** Hardware Reliability, Design-for-Test (DFT), Scan-Chain Implementation, and Fault Detection

This project demonstrates the implementation and verification of **Design-for-Test (DFT)** techniques within a 4x4 systolic AI accelerator. A **320-bit RTL-based scan chain** was implemented to provide serial access to the internal accumulators across 16 processing elements (PEs).

Using automated Stuck-at-1 (SA1) fault injection, the design successfully detected **320 out of 320 targeted accumulator-bit faults (100% detection under the tested conditions)**. The implementation was also validated through gate-level simulation, RTL-to-gate comparison, and the OpenLane physical-design flow using the SKY130 standard-cell library.

---

## DFT Implementation Details

### RTL Versions

The repository includes two RTL configurations:

* `hdl/`: Fault-injection RTL with `FAULT_ENABLE=1` by default, used for targeted SA1 detection experiments.
* `physical_design/src/`: Fault-free RTL with top-level `FAULT_ENABLE=0`, used for OpenLane synthesis, physical implementation, and gate-level verification.

The original OpenLane run configuration is preserved in `assets/reports/sa1_verified/config_run_original.json`. The accompanying `config.json` removes unsupported automatic scan-cell mapping options and has not been independently rerun.

* **Architecture:** 4x4 systolic array containing 16 processing elements.
* **Scan Chain Length:** 320 bits (16 PEs × 20-bit accumulators).
* **Scan Interface:** `scan_en`, `scan_in`, and `scan_out`.
* **Implementation:** RTL-based scan shifting using accumulator registers.
* **Cell Selection:** Standard flip-flops synthesized using the SKY130 `sky130_fd_sc_hd` library. Scan functionality is implemented in RTL rather than through dedicated scan-flop replacement.
* **Technology:** SKY130.
* **Fault Model:** Stuck-at-1 (SA1) faults targeting accumulator bits.

---

## Fault Injection & Detection Strategy

To evaluate fault detection, I implemented targeted SA1 fault injection within the **Processing Element (PE)** accumulator logic.

- **Fault Injection:** Individual accumulator bits are forced to logic 1 during functional accumulation.
- **Fault Locations:** All 20 accumulator bits across each of the 16 PEs were tested, giving 320 targeted fault locations.
- **Detection:** Fault-injected behavior was compared against a fault-free reference under the applied test stimulus.
- **Result:** All 320 targeted SA1 fault injections were detected.

**Fault Detection Rate: 320/320 = 100%**

This result applies only to the tested accumulator-bit faults and stimulus. It does not represent complete stuck-at fault coverage for the entire accelerator.

### Diagnostic Waveform Evidence

An initial experiment injected an SA1 fault into **Bit 5** of a 20-bit accumulator (`acc[5]`) to demonstrate the effect of an internal hardware fault.

The screenshots below compare the **Golden Model** (fault-free) and **Faulty Model** (fault-injected).

**Golden Waveform:**

![golden waveform](./assets/waveforms/waveform_golden.png)

**Faulty Waveform:**

![faulty waveform](./assets/waveforms/waveform_faulty.png)

These waveforms document the original single-bit fault experiment. The automated 320-location results are available in `results/sa1_320_results.txt`.

---

## Diagnostic Methodology

1. **Functional Phase:** With `scan_en` de-asserted, the processing elements perform their normal accumulation operations.
2. **Fault Injection:** A targeted accumulator bit is forced to logic 1 during functional operation.
3. **Shift Phase:** With `scan_en` asserted, the accumulator contents are shifted serially through the 320-bit scan chain.
4. **Detection:** The observed behavior is checked against the expected fault-free behavior to determine whether the targeted fault was detected.

The scan chain provides a mechanism for observing internal accumulator states without directly probing individual registers.

---

## Verification Results

The updated design was tested using RTL simulation, targeted fault injection, synthesized gate-level simulation, and post-route static timing analysis.

| Verification | Result |
|---|---|
| Targeted SA1 fault detection | 320/320 detected |
| 320-bit gate-level scan-chain verification | PASS |
| RTL vs. gate-level comparison | PASS (374 checked cycles) |
| Worst setup slack | +1.80 ns |
| Worst hold slack | +0.28 ns |
| Design Rule Check (DRC) | 0 reported violations |
| Layout Versus Schematic (LVS) | 0 reported errors |
| Maximum slew violations | 0 |
| Maximum capacitance violations | 0 |
| Maximum fanout violations | 36 |

The RTL-to-gate comparison checks the applied simulation sequence and is not a formal proof of equivalence for all possible inputs.

The remaining maximum-fanout violations are documented implementation constraints; the final reported setup and hold timing checks have positive slack.

---

## Physical Design & Timing Analysis

The fault-disabled accelerator was synthesized and implemented using **OpenLane/OpenROAD** with the SKY130 standard-cell library.

* **Clock Period Constraint:** 7.5 ns
* **Worst Setup Slack:** +1.80 ns
* **Worst Hold Slack:** +0.28 ns
* **Typical-Corner Power Estimate:** 49.7 mW
* **Core Area:** 371,636.43 µm²
* **DRC Violations:** 0 reported
* **LVS Errors:** 0 reported

The power value is an EDA tool estimate rather than a measured silicon result.

### Implementation Reports

The verified implementation reports are available in:

`assets/reports/sa1_verified/`

* `config.json` — OpenLane configuration.
* `31-rcx_sta.summary.rpt` — Final static timing summary.
* `31-rcx_sta.power.rpt` — Power estimation report.
* `drc.rpt` — Design rule checking results.
* `metrics.csv` — Physical-design metrics and LVS results.

The synthesized gate-level netlist is stored in:

`assets/netlist/sa1_verified/top_accelerator.v`

Earlier physical-design reports and layouts are retained separately for reference.

---

## Project Contents

* `hdl/`: Verilog implementation of the systolic array, processing elements, and scan-chain logic.
* `tb/`: Functional simulation, scan-chain, and fault-injection testbenches.
* `verification/`: RTL-versus-gate-level comparison testbench and reference RTL.
* `run_sa1_320.sh`: Automated targeted SA1 fault-injection testing script.
* `results/sa1_320_results.txt`: Recorded results from the 320 targeted fault tests.
* `assets/reports/sa1_verified/`: Verified OpenLane timing, power, DRC, and implementation reports.
* `assets/netlist/sa1_verified/`: Synthesized gate-level Verilog netlist.
* `assets/waveforms/`: Original golden and faulty diagnostic waveforms.
* `assets/visuals/`: Layout and schematic visualizations from the earlier implementation.

---

## Tools & Technologies

* **Hardware Description Language:** Verilog
* **Simulation:** Icarus Verilog
* **Waveform Analysis:** GTKWave
* **Synthesis:** Yosys
* **Physical Design:** OpenLane / OpenROAD
* **Technology:** SKY130 (`sky130_fd_sc_hd`)
* **Verification:** RTL simulation, targeted SA1 fault injection, gate-level simulation, and static timing analysis
