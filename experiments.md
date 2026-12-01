# Experimental Log
## 2D Ground Return Path Modeler

**Author:** Aryan Prasad  
**Software:** MATLAB

---

## Experiment 1: Baseline DC Model Validation

### Simulation Parameters

| Parameter | Value |
|---|---:|
| Grid dimensions | 61 × 41 |
| Total nodes | 2501 |
| Total branches | 4900 |
| Copper thickness | 35 µm |
| Copper resistivity | 1.68 × 10⁻⁸ Ωm |
| Sheet resistance | 0.00048 Ω/square |
| Injected current | 1 A |

### Results

| Quantity | Result |
|---|---:|
| Source voltage | 0.0013669946 V |
| Effective resistance | 0.0013669946 Ω |
| Maximum KCL error | 1.75637 × 10⁻¹³ A |
| Source power | 1.366994624409 × 10⁻³ W |
| Resistor power | 1.366994624410 × 10⁻³ W |
| Power difference | 1.28803 × 10⁻¹⁶ W |

### Observations

1. The nodal solution satisfies KCL with negligible numerical error.
2. Source power and total resistor dissipation agree.
3. The effective resistance of the network is approximately 1.367 mΩ.

### Conclusion

The baseline DC resistive network passes the KCL and power conservation checks.

---

## Experiment 2: Copper Thickness Dependence

### Objective

Investigate the effect of copper thickness on the effective resistance of the ground plane.

### Simulation Parameters

| Parameter | Value |
|---|---:|
| Grid dimensions | 61 × 41 |
| Total nodes | 2501 |
| Total branches | 4900 |
| Copper thickness | 70 µm |
| Copper resistivity | 1.68 × 10⁻⁸ Ωm |
| Sheet resistance | 0.00024 Ω/square |
| Injected current | 1 A |

### Results

| Quantity | Result |
|---|---:|
| Source voltage | 0.0006834973 V |
| Effective resistance | 0.0006834973 Ω |
| Maximum KCL error | 5.84532 × 10⁻¹³ A |
| Source power | 6.834973122044 × 10⁻⁴ W |
| Resistor power | 6.834973122042 × 10⁻⁴ W |
| Power difference | 2.22912 × 10⁻¹⁶ W |

### Observations

1. Doubling copper thickness from 35 µm to 70 µm reduced sheet resistance by 50%.
2. Effective resistance decreased from approximately 1.367 mΩ to 0.6835 mΩ.
3. The KCL error remained negligible.
4. Source power and resistor dissipation continued to agree within numerical precision.

### Theoretical Comparison

For a fixed geometry and material resistivity:

R_eff is proportional to 1/t.

Therefore, doubling copper thickness is expected to halve effective resistance.

The simulated effective resistance ratio is approximately 0.5, agreeing with the theoretical prediction.

### Conclusion

The simulation successfully reproduces the inverse relationship between copper thickness and effective resistance for the discretized resistive network.

---

## Future Experiments

1. Grid-resolution and numerical convergence study.
2. Effect of ground-plane dimensions on current distribution.
3. Effect of source and sink positions.
4. Frequency-dependent current distribution.