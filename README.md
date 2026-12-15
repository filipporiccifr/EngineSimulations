# Diesel Engine Simulation: from first principles to Diesel-RK

A self-directed study of internal combustion engine simulation. Each step of the
theory is first derived by hand, then implemented in MATLAB/Simulink with built-in
numerical checks, and finally compared against a full-cycle thermodynamic tool
([DIESEL-RK](https://diesel-rk.bmstu.ru/Eng/index.php)).

**Author:** Filippo Ricci, M.Sc. Mechanical Engineering (Aarhus University)

## Goals

- Understand the thermodynamics of a 4-stroke spark-ignition engine, compared with the Diesel and dual cycles
- Build a 0-D single-zone combustion model (Wiebe heat release, Woschni heat transfer)
- Set up and run a full-cycle simulation in DIESEL-RK
- Run a parametric study (injection timing, compression ratio, engine speed)
  and analyse the BSFC vs NOx trade-off

## Reference engine

KTM 690 LC4: single-cylinder, 4-stroke, spark-ignition motorcycle engine.
Diesel and dual cycles are kept as a comparison.

| Parameter | Value |
|---|---|
| Bore × stroke | 105 × 80 mm |
| Displacement | 692.7 cm³ |
| Connecting rod length | 140 mm (estimate) |
| Compression ratio ρ | 12.6 |
| Max power | 54 kW at 8000 rpm |
| Max torque | 73 Nm |

## Roadmap

| Day | Topic | Tools | Status |
|---|---|---|---|
| 1 | [Slider-crank kinematics and ideal cycles](day1_kinematics_ideal_cycles/) | MATLAB | In progress |
| 2 | [Single-zone combustion model](day2_single_zone_model/) | MATLAB, Simulink | Planned |
| 3 | [First DIESEL-RK simulation and model validation](day3_diesel_rk_first_run/) | DIESEL-RK, MATLAB | Planned |
| 4 | [Parametric study and optimisation](day4_parametric_study/) | DIESEL-RK, MATLAB, Simulink | Planned |

## Repository structure

```
├── day1_kinematics_ideal_cycles/   V(θ), piston speed, animation, Otto cycle (+ Diesel/dual)
├── day2_single_zone_model/         First-law model, Wiebe, Woschni
├── day3_diesel_rk_first_run/       DIESEL-RK inputs, exported results, validation
│   ├── inputs/
│   └── outputs/
├── day4_parametric_study/          SOI/CR/speed sweeps, mean-value Simulink model
└── docs/figures/                   Plots used in the READMEs
```

## How to run

Requires MATLAB R2019b or later. Open a day folder and run the script section by
section (Ctrl+Enter). Every section prints `OK` or `<<< ERROR` against analytical
reference values.

## Key results

*Updated as the project progresses.*

**Day 1 – ideal air-standard cycles, ρ = 12.6, same heat input (stoichiometric gasoline, 2419 J)**

| Cycle | Efficiency | IMEP | Peak pressure |
|---|---|---|---|
| Otto (main) | 63.7 % | 22.2 bar | 197 bar |
| Dual (α = 1.5) | 53.9 % | 18.8 bar | 52 bar |
| Diesel (τ = 4.33) | 47.2 % | 16.5 bar | 35 bar |

Ideal Otto: 103 kW at 8000 rpm vs 54 kW for the real engine (real BMEP 13.2 bar at max torque).

## References

- J. B. Heywood, *Internal Combustion Engine Fundamentals*, McGraw-Hill
- DIESEL-RK documentation and help system
- NPTEL, *IC Engines and Gas Turbines* (IIT Guwahati) and *Applied Thermodynamics for Engineers*

## License

MIT, see [LICENSE](LICENSE).
