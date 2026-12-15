# Day 1 – Slider-crank kinematics and ideal cycles

Script: [`day1_kinematics_ideal_cycles.m`](day1_kinematics_ideal_cycles.m)

## Theory

**Cylinder volume** (θ = 0 at TDC, a = S/2 crank radius, l rod length, ρ compression ratio):

$$V(\theta) = V_c + \frac{\pi B^2}{4}\left(a + l - a\cos\theta - \sqrt{l^2 - a^2\sin^2\theta}\right), \qquad V_c = \frac{V_d}{\rho-1}$$

$$\frac{dV}{d\theta} = \frac{\pi B^2}{4}\, a\sin\theta \left(1 + \frac{a\cos\theta}{\sqrt{l^2 - a^2\sin^2\theta}}\right)$$

**Ideal cycle efficiencies** (air-standard, constant specific heats). The Otto cycle is the main case, Diesel and dual cycles are for comparison:

$$\eta_{Otto} = 1 - \frac{1}{\rho^{\gamma-1}} \qquad
\eta_{Diesel} = 1 - \frac{1}{\rho^{\gamma-1}}\,\frac{\tau^\gamma - 1}{\gamma(\tau-1)}$$

with τ the cut-off ratio. Heat input from the fuel: $Q_{in} = \frac{m}{\lambda \, AFR_{st}} \, LHV$.

**Indicated mean effective pressure and torque** (4-stroke):

$$IMEP = \frac{\oint p\,dV}{V_d} \qquad T = \frac{IMEP \cdot V_d}{4\pi}$$

## Checks implemented

- V(TDC) = V_c and V(BDC) = V_c + V_d
- Analytical vs numerical dV/dθ
- Cycle-averaged |u_p| equals the mean piston speed 2·S·n
- Numerical cycle work (trapezoidal ∮p dV) vs closed-form efficiency
- Energy balance Q_in − Q_out = W

## Results

KTM 690 LC4, ρ = 12.6, stoichiometric gasoline (λ = 1), same heat input Q_in = 2419 J:

| Cycle | Efficiency | IMEP | Peak pressure | Peak temperature |
|---|---|---|---|---|
| Otto (main) | 63.7 % | 22.2 bar | 197 bar | 4996 K |
| Dual (α = 1.5) | 53.9 % | 18.8 bar | 52 bar | 3947 K |
| Diesel (τ = 4.33) | 47.2 % | 16.5 bar | 35 bar | 3821 K |

Ideal vs real: 103 kW (ideal Otto at 8000 rpm) vs 54 kW (real), real BMEP 13.2 bar at max torque.

Maximum piston speed 34.9 m/s at about 75° after TDC (mean piston speed 21.3 m/s at 8000 rpm).

## Takeaways

*To be completed after the exercises (E1–E6 in the script).*
