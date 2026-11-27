# Digital Signal Sampling and Aliasing Simulator (DSP Project 05)

**Course:** Digital Signal Processing (BS Computer Engineering — 4th Year)  
**Institution:** Samar State University  

A lightweight, terminal-based MATLAB simulator that demonstrates the Nyquist sampling criterion and aliasing by comparing a high-resolution reference sinusoid against discrete-time samples at adjustable sampling frequencies.

---

## Features

- **Professional Terminal UI:** Clean ASCII art banner and numbered menu in MATLAB's Command Window (no heavy GUI or App Designer required).
- **Custom Simulation Mode:** Adjust signal frequency (`f`), sampling frequency (`fs`), amplitude (`A`), and duration (`T`).
- **Automated Test Suite:** Runs 4 standard test cases (below Nyquist, non-zero aliasing, exact Nyquist boundary, and above Nyquist) and prints a formatted comparison table.
- **Time & Frequency Plots:** Generates labeled time-domain waveforms (`plot` + `stem` markers) and one-sided FFT magnitude spectra with the `fs/2` folding limit.

---

## Requirements

- MATLAB (any recent version; no extra toolboxes required)
- No external `.wav` or data files needed

---

## How to Run

1. Clone or download this repository:

   ```bash
   git clone https://github.com/CoDeX-Ray/DSP_Project.git
   ```

2. Open MATLAB and set your **Current Folder** to the repository directory.

3. In the MATLAB Command Window, run:

   ```matlab
   sampling_aliasing_sim
   ```

4. Choose an option from the menu:
   - **`1` (Custom Simulation):** Enter your own `f`, `fs`, `A`, and `T` (or press `Enter` to use defaults).
   - **`2` (Standard Test Cases):** Automatically generates all 4 comparison plots and prints the summary table.
   - **`3` (Exit):** Closes the simulator.

---

## Standard Test Cases Included

| Case | Signal Freq (`f`) | Sampling Freq (`fs`) | Nyquist (`2*f`) | Condition | Apparent Freq |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | 100 Hz | 100 Hz | 200 Hz | Below Nyquist | 0.0 Hz (DC) |
| 2 | 400 Hz | 500 Hz | 800 Hz | Below Nyquist | 100.0 Hz (Aliased) |
| 3 | 100 Hz | 200 Hz | 200 Hz | At Nyquist Boundary | Zero-crossing (`~0` amp) |
| 4 | 100 Hz | 1000 Hz | 200 Hz | Above Nyquist | 100.0 Hz (Valid) |

---

## Group Roles (3 Members)

- **Member 1:** MATLAB implementation (`sampling_aliasing_sim.m`) and GitHub repository setup
- **Member 2:** Test case execution, FFT verification, and figure/table capture
- **Member 3:** Technical report (5–10 pages) and oral defense preparation
