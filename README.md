# ADRC–PI Landsman Converter

## Design Methodology and Performance Evaluation of Active Disturbance Rejection Control for a Non-Minimum-Phase Landsman DC–DC Converter

This repository provides the MATLAB/Simulink models, computational scripts, numerical results, and reproducibility materials associated with the design and evaluation of an Active Disturbance Rejection Control (ADRC) strategy for a fourth-order Landsman DC–DC converter.

The proposed methodology combines analytical modeling, small-signal characterization, nonlinear control design, extended state observer (ESO) sensitivity analysis, and switched-circuit simulation under different operating conditions.

## Authors

- Mario Eduardo González Niño
- Edwin Francis Cárdenas Correa
- Edgar Absalón Torres Barahona
- Luis David Patarroyo Gutiérrez
- Oscar Humberto Sierra Herrera

## Research Objectives

- Characterize the non-minimum-phase dynamics of the Landsman converter.
- Evaluate the nonlinear ADRC architecture with additional integral action.
- Investigate the influence of ESO parameter variations.
- Compare ADRC and PI controllers under equivalent operating conditions.
- Evaluate performance under different control-channel noise amplitudes.
- Assess fixed-gain performance across different input voltages and resistive loads.
- Provide reproducible simulation and numerical analysis materials.

## Methodological Framework

```mermaid
flowchart TD
    A[Averaged Converter Modeling] --> B[Small-Signal Characterization]
    B --> C[Nonlinear ADRC Design]
    C --> D[Controller and Observer Sensitivity Analysis]
    D --> E[Switched-Circuit Performance Evaluation]
    E --> F[Fixed-Gain Operating-Grid Assessment]
    F --> G[Quantitative Performance Comparison]
```

## Converter and Simulation Parameters

| Parameter | Value |
|---|---:|
| Nominal output power | 2000 W |
| Reference voltage magnitude | 48 V |
| Nominal input voltage | 36 V |
| Nominal disturbed input voltage | 28 V |
| Nominal load resistance | 1.152 Ω |
| Inductor L1 | 14.1 µH |
| Inductor L2 | 2.5 µH |
| Capacitor C1 | 238.2 µF |
| Capacitor C2 | 25 µF |
| Switching frequency | 50 kHz |
| Simulation time | 100 ms |
| Input disturbance time | 50 ms |
| Maximum solver step | 1 µs |
| Solver | ode23t |

## Selected Controller Parameters

| Parameter | PI | ADRC |
|---|---:|---:|
| Proportional gain | 0.000147 | — |
| Integral gain | 1.7 | 1.7 |
| ESO β₁ | — | 90 |
| ESO β₂ | — | 35 |
| ESO β₃ | — | 4 |
| Nominal control gain b₀ | — | 30 |

These parameters correspond to the principal matched-integral-gain comparison.

## Operating-Grid Evaluation

The controllers were evaluated across 25 operating conditions without retuning their selected parameters.

| Variable | Evaluated values |
|---|---|
| Final input voltage | 28, 32, 36, 38, 40 V |
| Load level | 50, 75, 100, 110, 120% |
| Command-noise standard deviation | 0.002 |
| Random seed | 23341 |
| Number of paired conditions | 25 |

The load remains constant within each simulation. The operating grid therefore evaluates sensitivity to different load levels rather than dynamic load disturbances.

## Main Results

| Performance indicator | Mean ADRC reduction relative to PI | Conditions favoring ADRC |
|---|---:|---:|
| Integral Squared Error (ISE) | 6.95% | 25/25 |
| Control Total Variation (TV) | 31.50% | 25/25 |
| Post-disturbance Total Variation | 47.21% | 25/25 |

The percentage reduction is calculated independently for each operating condition as:

Reduction (%) = 100 × (1 − ADRC metric / PI metric)

The results demonstrate that the selected ADRC configuration achieves lower integrated squared voltage error and smoother recorded control commands across the investigated operating grid.

PI performs better in other tracking indicators, including IAE, ITAE, and ITSE. Consequently, the comparison identifies a performance trade-off rather than universal superiority of either controller.

## Repository Structure

```text
ADRC-PI-Landsman-Converter/
│
├── 01_model/
│   ├── snapshots/
│   ├── fal.m
│   └── fhan.m
│
├── 02_scripts/
│   ├── initialize_model.m
│   ├── run_simulation.m
│   ├── run_gain_sweep.m
│   ├── analyze_averaged_model.py
│   ├── analyze_results.py
│   └── analyze_signals.py
│
├── 04_results/
│   ├── analytical/
│   ├── initial_gain_exploration/
│   ├── metrics_fase1.csv
│   ├── metrics_fase2.csv
│   ├── metrics_robustez.csv
│   ├── observer_design.csv
│   ├── status_robustez.csv
│   ├── Mapa_robustez.csv
│   └── Resumen_robustez.csv
│
├── docs/
├── tests/
├── landsman_fase1.m
├── landsman_fase2.m
├── landsman_robustez.m
├── requirements.txt
├── CITATION.cff
└── README.md
```

## Software Requirements

### MATLAB

- MATLAB R2023b
- Simulink
- Simscape Electrical
- Specialized Power Systems

### Python

- Python 3.10 or later
- NumPy
- Pandas
- SciPy
- Matplotlib

Install the Python dependencies using:

```bash
pip install -r requirements.txt
```

## Simulation Reproducibility

Open MATLAB and select the repository root as the current working directory.

### Initialize the selected model

```matlab
addpath('02_scripts');

mdl = initialize_model(1.7);

open_system(mdl);
```

### Original integral-gain sensitivity analysis

```matlab
run_gain_sweep;
```

### Integral-gain and noise comparison

```matlab
landsman_fase1('rapido');
```

### Extended state observer sensitivity analysis

```matlab
landsman_fase2('rapido');
```

### Fixed-gain operating-grid evaluation

```matlab
landsman_robustez(0.002);
```

The simulation scripts automatically export the corresponding numerical results and time-domain signals into the `reproduced/` directory.

## Numerical Analysis

The analytical converter model can be evaluated independently using:

```bash
python 02_scripts/analyze_averaged_model.py
```

To reproduce the comparative numerical analysis and summary figures:

```bash
python 02_scripts/analyze_results.py
```

To verify the consistency of the stored numerical results:

```bash
python tests/verify_results.py
```

The repository contains the aggregated results and scripts associated with 43 paired simulations performed after the initial five-gain sensitivity analysis.

## Data Availability

To maintain a lightweight repository, the complete raw switching-level time series and large graphical files are not distributed.

The archived Simulink models and simulation scripts allow these signals to be regenerated. Numerical result tables are included to facilitate direct inspection and independent post-processing.

## Research Scope

The reported results are based on numerical simulations. The operating-grid assessment does not constitute a formal proof of robust stability or experimental hardware validation.

Likewise, total variation is a measure of the recorded control command and should not be interpreted directly as switching losses or converter efficiency.

## Citation

If you use these models, scripts, or numerical results in your research, please cite the associated manuscript:

> González Niño, M. E.; Cárdenas Correa, E. F.; Torres Barahona, E. A.; Patarroyo Gutiérrez, L. D.; Sierra Herrera, O. H. Design Methodology and Performance Evaluation of Active Disturbance Rejection Control for a Non-Minimum-Phase Landsman DC–DC Converter.

Additional publication metadata will be incorporated upon publication.

## License

The software and data license will be established following author and institutional approval. Third-party software and components remain subject to their respective licenses.
