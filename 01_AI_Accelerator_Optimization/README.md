
# AI Accelerator Optimization: RTL-to-GDSII PPA Analysis

**Architecture:** 4x4 Systolic Array | **Technology:** SkyWater 130nm | **Flow:** OpenLane/OpenROAD

This project explores the physical implementation and Power-Performance-Area (PPA) characteristics of a 4x4 systolic AI accelerator using the SKY130 standard-cell library.

Three implementation configurations were evaluated with different timing constraints, synthesis strategies, and placement-utilization settings.

The primary objective was to understand how physical-design constraints influence achievable clock timing, estimated power consumption, and synthesized standard-cell area.

---

## Architecture & Design Specifications

* **Architecture:** 4x4 systolic array containing 16 processing elements (PEs).
* **Processing Elements:** Multiply-Accumulate (MAC) operations.
* **Input Precision:** 8-bit data.
* **Accumulator Width:** 20 bits.
* **Data Flow:** Weight-stationary systolic architecture with input skewing.
* **Technology:** SkyWater 130nm.
* **Standard-Cell Library:** `sky130_fd_sc_hd`.
* **Physical Design Flow:** OpenLane/OpenROAD.

---

## PPA Comparison Results

The following results were extracted from the archived OpenLane configurations and reports.

| Metric | Base | Fastest | Efficient |
| :--- | ---: | ---: | ---: |
| **Clock Period Constraint** | 10.0 ns | 5.15 ns | 10.0 ns |
| **Frequency Implied by Constraint** | 100 MHz | 194.2 MHz | 100 MHz |
| **Worst Setup Slack** | +2.81 ns | +0.04 ns | +2.92 ns |
| **Worst Hold Slack** | +0.33 ns | +0.24 ns | +0.33 ns |
| **Estimated Total Power** | 23.6 mW | 58.9 mW | 22.4 mW |
| **Synthesized Cell Area** | 92,796.50 µm² | 123,248.20 µm² | 92,796.50 µm² |
| **Synthesized Cell Count** | 8,643 | 12,309 | 8,643 |

**Note:** Cell area and cell count come from the saved synthesis statistics. They are not final die-area or post-route standard-cell-count measurements.

The listed clock frequencies correspond to the saved clock period constraints. They should not be interpreted as independently characterized maximum operating frequencies.

Power measurements are EDA estimates under the reports' activity and analysis assumptions, not physical silicon measurements.

---

## Engineering Analysis & Trade-offs

### 1. High-Performance Configuration

The fastest implementation used a 5.15 ns clock constraint with the `DELAY 1` synthesis strategy and timing-oriented resizer optimizations.

The final timing report shows:

* **Clock Constraint:** 5.15 ns
* **Worst Setup Slack:** +0.04 ns
* **Worst Hold Slack:** +0.24 ns
* **Estimated Power:** 58.9 mW
* **Synthesized Cell Area:** 123,248.20 µm²

The positive setup slack indicates that this run met its specified timing constraint under the reported analysis conditions.

Compared with the baseline, the fastest configuration used more synthesized cell area and had a higher estimated power consumption.

### 2. Baseline Configuration

The baseline used a 10 ns clock constraint, 40% floorplan core-utilization setting, and a placement-density target of 0.45.

Its final reports show:

* **Worst Setup Slack:** +2.81 ns
* **Worst Hold Slack:** +0.33 ns
* **Estimated Power:** 23.6 mW
* **Synthesized Cell Area:** 92,796.50 µm²

This configuration serves as a reference for evaluating the other implementation settings.

### 3. Efficient Configuration

The efficient implementation used:

* **Clock Constraint:** 10 ns
* **Floorplan Core Utilization Setting:** 65%
* **Placement Density Target:** 0.70
* **Synthesis Strategy:** `AREA 0`

Its final reports show:

* **Worst Setup Slack:** +2.92 ns
* **Worst Hold Slack:** +0.33 ns
* **Estimated Power:** 22.4 mW
* **Synthesized Cell Area:** 92,796.50 µm²

The estimated power is approximately 5.1% lower than the baseline estimate.

The saved synthesis reports show the same standard-cell area and cell count for the base and efficient configurations. Therefore, no synthesized cell-area reduction is claimed between these runs.

### 4. Overall Trade-offs

The high-performance configuration met a tighter clock constraint at the cost of increased synthesized cell area and estimated power.

The baseline and efficient configurations used the same 10 ns clock constraint but different implementation settings.

The efficient configuration produced a slightly lower estimated power result and higher reported setup slack than the baseline, while retaining the same synthesized cell area.

These results demonstrate how design-flow settings affect implementation metrics, although they do not isolate the effect of any single parameter.

---

## Physical Design Gallery

### GDSII Layout Comparison

The following screenshots show the layouts generated during the OpenLane physical-design flow.

**Base Layout:**

![Base Layout](./assets/visuals/base/base_layout.png)

**Fastest Layout:**

![Fastest Layout](./assets/visuals/fastest/fastest_layout.png)

**Efficient Layout:**

![Efficient Layout](./assets/visuals/efficient/efficient_layout.png)

### Standard-Cell Layout Detail

The following views show closer inspection of the standard-cell placement and routing.

**Base:**

![Base Zoom](./assets/visuals/base/base_zoom.png)

**Fastest:**

![Fastest Zoom](./assets/visuals/fastest/fastest_zoom.png)

**Efficient:**

![Efficient Zoom](./assets/visuals/efficient/efficient_zoom.png)

---

## Repository Structure

* `hdl/`: Verilog source files for the systolic accelerator and processing elements.
* `tb/`: Testbenches for functional simulation.
* `assets/netlist/`: Archived synthesized netlists and layout artifacts.
* `assets/reports/`: Configuration files, timing summaries, power estimates, and synthesis statistics for each run.
* `assets/visuals/`: GDSII layout screenshots and physical-design visualizations.
* `assets/waveforms/`: Simulation waveform captures.

---

## Implementation Configurations

The saved configuration files are located at:

* `assets/reports/base/base_config.json`
* `assets/reports/fastest/fastest_config.json`
* `assets/reports/efficient/efficient_config.json`

The configuration files contain the clock settings, synthesis strategies, and physical-design parameters used for each implementation.

### Reproducing the Flow

1. Install the compatible OpenLane/OpenROAD environment and SKY130 PDK.
2. Set up the Verilog source files as an OpenLane design.
3. Select one of the archived configuration files.
4. Run the OpenLane flow using the selected configuration.
5. Compare the generated timing, power, and area reports against the archived results.

Exact results can vary with tool versions, PDK versions, and implementation settings. Reproduction with a different environment has not been independently verified.

---

## Tools & Technologies

* **RTL:** Verilog
* **Simulation:** Icarus Verilog
* **Waveforms:** GTKWave
* **Synthesis:** Yosys
* **Physical Design:** OpenLane / OpenROAD
* **Technology:** SKY130 (`sky130_fd_sc_hd`)
* **Analysis:** Static Timing Analysis, power estimation, synthesized cell-area analysis, and GDSII inspection
