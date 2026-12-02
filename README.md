
# VLSI Design & AI Hardware Portfolio

### RTL-to-GDSII | PPA Optimization | Design-for-Test (DFT)

This repository showcases my work in digital VLSI design, focusing on the implementation, physical optimization, and verification of a 4x4 systolic AI accelerator using Verilog, OpenLane/OpenROAD, and the SkyWater 130nm PDK.

The projects cover RTL development, synthesis, place-and-route, static timing analysis, power estimation, scan-chain implementation, and targeted hardware fault detection.

---

## Technical Toolkit

* **Technology:** SkyWater 130nm (`sky130_fd_sc_hd`)
* **RTL Design:** Verilog
* **Synthesis:** Yosys
* **Physical Design:** OpenLane, OpenROAD
* **Verification:** Icarus Verilog, GTKWave
* **Physical Analysis:** Static Timing Analysis (STA), power/area reports, DRC, LVS, and GDSII inspection

---

## Project Highlights

### 1. AI Accelerator: PPA Optimization (RTL-to-GDSII)

**Focus:** Power, Performance, and Area (PPA) analysis.

Implemented a 4x4 systolic AI accelerator using the SKY130 standard-cell library and evaluated three physical-design configurations to study the impact of clock constraints, synthesis strategies, and utilization settings.

* **High-Performance Configuration:** Met a 5.15 ns clock constraint (approximately 194.2 MHz) with +0.04 ns setup slack.
* **Baseline Configuration:** Met a 10 ns clock constraint with +2.81 ns setup slack and an estimated power of 23.6 mW.
* **Efficient Configuration:** Met a 10 ns clock constraint with +2.92 ns setup slack and an estimated power of 22.4 mW.
* **Physical Design:** Generated synthesized netlists, timing/power reports, and GDSII layouts for the three configurations.

These results demonstrate the trade-offs between timing constraints, synthesized cell area, and estimated power consumption.

**[View Project 1: PPA Optimization](./01_AI_Accelerator_Optimization)**

---

### 2. AI Accelerator: DFT & Diagnostic Fault Analysis

**Focus:** Scan-chain implementation, fault detection, and gate-level verification.

Implemented an RTL-based 320-bit scan chain across the 16 processing elements of a 4x4 systolic accelerator to enable serial observation of internal accumulator states.

* **Scan-Chain Implementation:** Implemented 320-bit RTL-based scan shifting through the internal accumulator registers.
* **Fault Injection:** Detected 320 out of 320 targeted Stuck-at-1 (SA1) accumulator-bit fault injections under the tested stimulus.
* **Gate-Level Verification:** Verified the 320-bit synthesized scan chain and matched RTL and gate-level outputs across 374 checked cycles.
* **Physical Design:** Achieved +1.80 ns worst setup slack and +0.28 ns worst hold slack under a 7.5 ns clock constraint.
* **Physical Verification:** Obtained zero reported DRC violations and zero reported LVS errors.

The 100% detection result applies to the targeted accumulator-bit fault locations under the tested stimulus, not to all possible faults in the accelerator.

**[View Project 2: DFT & Fault Analysis](./02_AI_Accelerator_DFT_Fault_Analysis)**

---

## Engineering Skills Demonstrated

1. **RTL Design:** Development of processing elements, systolic-array interconnections, and scan-chain logic.
2. **PPA Optimization:** Evaluation of design configurations using timing, power, and area reports.
3. **Physical Implementation:** Synthesis, floorplanning, placement, clock tree synthesis, routing, and physical verification.
4. **Timing Analysis:** Interpretation of setup/hold slack and implementation constraints.
5. **Design-for-Test:** RTL-based scan implementation and targeted stuck-at fault injection.
6. **Verification:** RTL simulation, automated fault testing, and gate-level output comparison.

---

## Repository Structure

* `01_AI_Accelerator_Optimization/`: PPA optimization configurations, reports, layouts, and RTL.
* `02_AI_Accelerator_DFT_Fault_Analysis/`: Scan-chain implementation, fault-injection testing, gate-level verification, and physical-design reports.

Each project directory contains its own README with implementation details and experimental results.

---

## About Me

I am a Master's student in Computer Engineering at Virginia Tech, with interests in VLSI design, ASIC/RTL design, physical design, design verification, and design-for-test methodologies.

My work focuses on developing and verifying digital hardware using industry-relevant design methodologies and open-source EDA tools.

**Connect with me:**
* **Email:** pandetimokshith@gmail.com
* **GitHub:** [shivp0606](https://github.com/shivp0606)

---

## Notes

All reported timing, power, and area values are based on the archived EDA reports. Power values are tool-generated estimates, and clock frequencies are derived from implemented clock constraints rather than measured silicon performance.
