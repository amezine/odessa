# Octave note

Tested on 26 December 2026 with GNU Octave 8.4 on Linux, without a display. Nothing was changed in the code for Octave. The results below are for that version, and a newer one may do better.

**In short:** the plain functions work. No class based on `Entity` loads, which means the models, the UKF class and EDEN do not run.

## What works

| Tested | Result |
|:--|:--|
| `ukf_predict1`, `ukf_update1` on a linear system | Same as the exact Kalman filter, to 1e-14 |
| `schol`, `gauss_pdf` | Correct |
| `num2cellstr`, `isodd`, `insert`, `rgb` | Correct |
| `argchk`, with valid arguments | Correct |
| `noise`, `genfilename`, `root`, `verbose`, `Workbar` (disabled) | Run without error |
| `Array` (the class does not derive from `Entity`) | Loads |

## What fails

In the order in which the problems appear:

| Problem | Where | Effect |
|:--|:--|:--|
| `dynamicprops` does not exist | `Entity` | Blocks every class except `Array` |
| `events`, `notify` and `addlistener` do not exist | `Entity`, `Quantity`, `State`, `Derivative`, `TimeSeries`, `TreeSearch`... | Blocks equations: `x' == ...` uses events to attach the equation to the state |
| Arrays of objects cannot be filled with `[obj(:).p] = c{:}` | `Quantity`, `Entity.set_`, networks | Blocks `State({'a','b'})`, `Parameter('k',3)`, and every network constructor |
| `timeseries` does not exist | `TimeSeries` | Blocks simulation results |
| `import` does not exist | `ui.axes` | Blocks `TimeSeries.plot` |
| `MException` and `throwAsCaller` do not exist | `argchk` | A wrong argument gives a confusing message |
| `arguments` is a reserved word | `src/symbolic/@Function/mex.m` | The file does not parse |

The later problems were found by adding an empty `dynamicprops` class in a temporary copy. With it, 27 of 33 classes could be created, and `k * x` gave the right formula. `x'`, `hill` and `Ode` still failed.

## Not tested, but likely to fail

- **Compiled solver:** `extern/odemex` calls `mex` with Matlab options and links libraries compiled for Matlab. Octave has its own `mex`. The alternative is `ode45`, which Octave has.
- **Progress window:** `Workbar` uses `timer`, which Octave lacks. Keep it off with `workbar off`.
- **Figures:** `boxplot` and `mvnpdf` need the Octave `statistics` package.

## Options for later

1. **Use only the plain functions.** Write the model as an ordinary function, and call `ode45`, `ukf_predict1` and `ukf_update1` directly. This is the shortest way to test the estimation of the thesis.
2. **Adapt the classes.** Replace the events with direct calls, arrays of objects with cells, and `timeseries` with a structure. This affects most of `src/core` and `src/symbolic`, so it is close to a rewrite.
3. **Use Matlab for a short time**, with a trial or a university license, to run the archive as it is.
