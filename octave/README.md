# Standalone Octave Implementation (Approach 1)

This folder implements the core numerical and active-learning pipeline from the thesis directly in GNU Octave using `lsode-adams` (compiled Fortran ODEPACK) and reusing `extern/ekfukf` (`ukf_predict1`, `ukf_update1`), avoiding the MATLAB-only OO framework in `src/` (`dynamicprops`, `events`, `timeseries`, etc.).

The original files in `src/` and `extern/` are untouched.

## Files

| File | Purpose |
| :--- | :--- |
| `setup_octave.m` | Adds `octave/` and `extern/ekfukf/` to the Octave path |
| `dream7_model1.m` | Plain-struct ODE constructor matching `src/biology/networks/dream6_constructor2.m` (precomputed edge indices) |
| `simulate_ode.m` | Unified ODE wrapper defaulting to `lsode-adams` with cached `lsode_options` (also supports `lsode-stiff`, `ode15s`/SUNDIALS IDA, `ode45`, `ode23`) |
| `ukf_filter.m` | The missing predict/update loop referenced by `src/estimation/@UKF/run.m` |
| `ukf_estimate_ode.m` | Augmented-state UKF parameter estimator (defaults to `lsode-adams`; supports heteroscedastic `sigma_obs = @(y) ...`, bounds, `NaN` masking, batch mode) |
| `ukf_merge_models.m` | Multi-start / multi-model UKF parameter merging (`inv_var`, `score`, `geom`; thesis Section 6.2.1.a/b) |
| `compute_scores.m` | Objective/evaluation criteria: `log_rmse`, `chi2`, `reduced_chi2`, `ks`, `dream7_dparam`, `dream7_dprot` (Section 6.2.1.d + DREAM7) |
| `build_version_space.m` | Version space construction and filtering with importance weights (Algorithm 6) |
| `reward_functions.m` | UCT active-learning rewards operating on cached predictions: `disagreement` (Alg. 8), `vs_shrinkage` (Alg. 9), `param_info` (Alg. 10) |
| `baax_uct.m` | Fixed-horizon UCT / UCB1 tree search ported from `src/design/@Baax/Baax.m` |
| `baax_uct_budget.m` | Variable-cost budget-aware UCT supporting DREAM7 credit costs and sampling without replacement |
| `dream7_experiments.m` | DREAM7 Model 1 experiment catalog, credit costs, perturbations, and heteroscedastic noise model (Meyer et al. 2014, `PMC3927870`) |
| `benchmark_solvers.m` | Speed and accuracy comparison across Octave ODE solvers |
| `demo_ukf_dream7.m` | 2-gene GRN batch UKF estimation and UCT smoke test (`lsode-adams`) |
| `demo_dream7_active_learning.m` | 9-gene DREAM7 scale check + closed-loop 3-gene active-learning demo (UCT vs. Random + sequential UKF refinement) |

## Quick start

From the repository root:

```bash
octave --no-gui --quiet --eval "addpath('octave'); demo_ukf_dream7"
octave --no-gui --quiet --eval "addpath('octave'); demo_dream7_active_learning"
octave --no-gui --quiet --eval "addpath('octave'); benchmark_solvers"
```

To use the exact DREAM7 Model 1 9-gene incidence matrix and ground-truth parameters (from Synapse `syn2821735` / BMC Systems Biology Additional file 1) once downloaded:

```octave
setup_octave();
spec = dream7_experiments(Inc_9x9, struct('true_params', p_true_45));
```

## DREAM7 Model 1 specification used (from `PMC3927870`)

- **Structure:** 9 genes, 18 states (`r1..r9`, `p1..p9`), 13 directed regulatory links, 45 parameters (`9 gamma + 9 rho + 13 Kd + 13 h + 1 k`; mRNA degradation fixed at `1`).
- **Perturbation costs & input mapping** (matching `dream6_constructor2.m`):
  - Wildtype: `0` credits (all inputs `0`)
  - Gene deletion (KO): `800` credits (`u.ko(i) = 1`; thesis `u_ko = 0`)
  - siRNA knock-down (KD, 10× mRNA degradation): `350` credits (`u.kd(i) = 9`; thesis `u_kd = 10`)
  - RBS-down (10× lower translation): `450` credits (`u.oe(i) = -0.9`; thesis `u_rbs = 1/10`)
- **Assay costs:**
  - Fluorescence (2 proteins, every `1` time unit): `400` credits
  - Low-res microarray (all mRNAs, every `4` time units): `500` credits
  - High-res microarray (all mRNAs, every `2` time units): `1000` credits
- **Noise model:** `v_noisy = max(0, v + 0.1 * g1 + 0.2 * g2 * v)` with `g1, g2 ~ N(0, 1)`, variance `0.01 + 0.04 * v^2`.
- **Placeholder note:** Because the exact 9-gene adjacency matrix and 45 parameter values are stored in the Synapse `syn2821735` archive / paper Additional file 1 (not in the repo), the built-in `'benchmark_9gene'` preset uses a 9-gene, 13-edge placeholder topology matching the exact state and parameter counts.

## Latest verified results (GNU Octave 8.4.0, `lsode-adams`)

- **`demo_ukf_dream7`:** 2-gene GRN, 2 merged experiments, 8 passes in **43.52 s** (down from 98.97 s with `lsode-stiff`). Recovered `gamma1 = 2.1969` (true `2.2`), `gamma2 = 1.6164` (true `1.6`), `k = 0.8026` (true `0.8`).
- **`demo_dream7_active_learning`:**
  - Part 1 (9-gene, 45 params, 196 candidate experiments): 4× WT/KO/KD/RBS trajectories in **552.3 ms**.
  - Part 2 (3-gene IFFL, budget 3500 credits, 60-hypothesis pool):
    - Precompute (per unique perturbation): **40.79 s**
    - Budget-aware UCT (`param_info`, 600 rollouts): **2.81 s**, selected 5 experiments (`3050/3500` credits)
    - Held-out `D_prot`: UCT version space **`0.6146`** vs. Random mean `2.1680`; after sequential UKF refinement (**27.39 s**): **`D_param = 0.0018`** (from `0.4528`), **`D_prot = 0.1741`**.
