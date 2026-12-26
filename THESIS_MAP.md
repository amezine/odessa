# Thesis map

Chapters, sections and algorithms are numbered as in the thesis. The links go to the [English translation](https://amezine.github.io/active-learning-biological-systems/). The links between files and sections were made by comparing the code with the text, because the code itself does not cite the thesis.

## From the thesis to the code

| Thesis | Code | State |
|:--|:--|:--|
| [1.4](https://amezine.github.io/active-learning-biological-systems/chapter-1-systems-biology.html) Gene regulatory networks, Hill functions | `src/biology/networks/hill.m`, `src/biology/` | Present |
| [2.1](https://amezine.github.io/active-learning-biological-systems/chapter-2-parametric-identification.html) State-space model | `src/models/@SSM`, `src/models/@Ode` | Present |
| 2.2.1, Algorithm 1: UKF for parameter estimation | `src/estimation/@UKF`, `extern/ekfukf` | **Incomplete**: the `filter` method is missing |
| 2.2.2.a Nelder-Mead | `src/estimation/@NelderMead` | **Unfinished**: stops after building the simplex |
| 2.2.2.b and 6.2.1.c Scatter search (eSS) | None | The thesis used the MEIGO library, which is not in the sources |
| [3.3.2](https://amezine.github.io/active-learning-biological-systems/chapter-3-machine-learning.html), Algorithm 3: UCB1 | `src/design/@Baax/Baax.m` (`decision`), `extern/mabandits` | Present |
| 3.3.3 Monte Carlo tree search, UCT | `src/design/@TreeSearch`, `src/design/@Baax` | Present |
| [6.1](https://amezine.github.io/active-learning-biological-systems/chapter-6-eden.html), Algorithm 5: EDEN | `src/design/@Eden` | **Incomplete**: `Eden.run` is empty |
| 6.2.1.a Model merging | `src/estimation/@UKF/run.m`, `'batch'` mode with several models | Depends on `filter` |
| 6.2.1.b UKF with several initializations | `src/estimation/@UKF/run.m` (one run per column of `MM`), `src/design/@Eden/uilearn.m` | Depends on `filter` |
| 6.2.1.d Objective functions | `src/design/@Eden/computeScore.m` | Only a log mean-squared-error score. The chi-squared and Kolmogorov-Smirnov criteria are missing |
| 6.3.1, Algorithm 6: version space | None | Missing. `Baax` receives it as an argument |
| 6.3.2, Algorithm 7: MCTS | `src/design/@Baax/Baax.m` (`learn`) | Present |
| 6.3.3, Algorithms 8 to 10: rewards | None | Missing. `Baax` receives the reward as a function |
| [7.1](https://amezine.github.io/active-learning-biological-systems/chapter-7-illustration.html) ODESSA, CVODE through MEX | `src/symbolic`, `src/models/@Ode`, `extern/odemex` | Present |
| 7.2 JAK/STAT: model, data, Figures 7.1 to 7.9, Tables 7.1 to 7.7 | None | Missing |
| 7.3.1 and 7.3.2.b DREAM7 model 1, Equations 7.4 and 7.5 | `src/biology/networks/dream6_constructor.m` (unperturbed), `dream6_constructor2.m` (perturbed) | Present, despite the names (see below) |
| 7.3.2 Costs, measurements and list of experiments | `src/design/@Experiment` (class only) | The list is missing |
| 7.3.3 and 7.3.4 UCT settings and results, Figures 7.12 to 7.15, Tables 7.11 to 7.15 | None | Missing |

### DREAM7 model 1

The `dream6_constructor2.m` equations have the form of Equation 7.5, with other conventions for the inputs. The unperturbed system has all inputs at 0 instead of 1:

| Perturbation | Thesis | `dream6_constructor2.m` |
|:--|:--|:--|
| Knock-out | `u_ko = 0` | `ko = 1` |
| Knock-down | `u_kd = 10` | `kd = 9` (the code multiplies by `1 + kd`, and limits `kd` to 1 by default) |
| Rbs-down | `u_rbs = 1/10` | `oe = -0.9` (the code multiplies by `1 + oe`, and limits `oe` to 0 or more by default) |

`dream7_constructor.m` is a different model: proteins only, with special cases for proteins 1, 3, 4, 5, 7 and 11. That suggests the 11-gene model of the challenge, which the thesis does not use. It also assigns the properties `synthesis` and `degradation`, which `Protein` does not have, so it should fail. It is kept because of its name and can be deleted.

## From the code to the thesis

Every class folder and function file of `src`:

| Code | Role | Thesis |
|:--|:--|:--|
| `core/@Entity` | Base class: names, copies, events | 7.1 |
| `core/@Array` | Array of objects of different classes | 7.1 |
| `core/@Network` | Nodes, incidence matrix and constructor of a network | 1.4, 7.1 |
| `core/@Model`, `@Data`, `@Algorithm`, `@Learner` | Abstract classes | 7.1 |
| `core/@TimeSeries` | Observed or simulated trajectories, and their plots | 7.1 |
| `symbolic/@Expression`, `@Quantity`, `@Constant`, `@Variable`, `@Parameter`, `@State`, `@Input`, `@Time` | Symbols and arithmetic | 7.1 |
| `symbolic/@Function`, `@Equation`, `@Derivative`, `@Transition` | Functions and equations | 7.1 |
| `symbolic/@C`, `@CQuantity` | Conversion to C | 7.1 |
| `symbolic/@Latex` | Conversion to LaTeX | 7.1 |
| `symbolic/Ones.m`, `Zeros.m`, `Fraction.m` | Symbolic constants and fractions | 7.1 |
| `symbolic/shortcuts/` | Declare several symbols in one line | 7.1 |
| `biology/@Specie`, `@MRna`, `@Protein`, `@Reaction` | Species and reactions | 1.4 |
| `biology/networks/hill.m` | General Hill model | 1.4 |
| `biology/networks/dream6_constructor.m`, `dream6_constructor2.m` | DREAM7 model 1 | 7.3.1, 7.3.2 |
| `biology/networks/dream7_constructor.m` | Another DREAM7 model | Not used |
| `models/@DynamicalSystem`, `@Ode` | Differential equation models, with `ode45` or CVODES | 1.4, 7.1 |
| `models/@SSM` | Model with an observation function | 2.1 |
| `models/@Distribution`, `@Normal` | Normal distribution | Appendix A |
| `estimation/@UKF` | Estimation by UKF | 2.2.1, 6.2 |
| `estimation/@NelderMead` | Nelder-Mead | 2.2.2, 6.3.3.e |
| `design/@Eden` | EDEN algorithm | 6.1 |
| `design/@Experiment` | Experiment: model, cost, perturbation, observation | 6.1, 7.3.2 |
| `design/@TreeSearch`, `@Baax` | Tree search with a bandit in each node | 3.3.3, 6.3.2 |
| `utils/` | Noise, file names, messages, figures | None |

## Known gaps

These were found by reading the code. Nothing was corrected.

**Missing or empty**

- `src/estimation/@UKF/run.m:166` calls `obj.filter(...)`. No class or function of the sources defines `filter` with these arguments. Every UKF estimation goes through this line. The removed `CKF.run` of the original sources has the predict and update loop of a sister class, and its leftover `alpha, beta, kappa` suggest it was copied from the UKF.
- `Eden.run` and `TreeSearch.remove` are empty.
- `NelderMead.run` builds the first simplex, then calls `funfcn` and `varargin`, which are not defined there.
- `Specie.colon` (`A:B`) uses the class `Oligomer`, which is missing.
- `Baax.demo` uses `obj.tree`, which does not exist. It belongs to an earlier way of storing the tree.
- `TreeSearch.nnodes` has no getter.
- The scripts that ran the experiments and drew the figures are missing, and so are the data.

**Probable errors**

- `Experiment` has a `modifier` for the perturbation, but `simulate` never applies it.
- `Expression.times` computes the product of two constants with `^` instead of `*`.
- `Expression.mldivide` uses `str1` and `str2` before they are defined.
- `Quantity.ge`, called without output, sets `max` instead of `min`.
- `Input.unassign` triggers the event `setValue`, but the event is called `valueSet`.
- `Specie.removeReaction` uses `reactions`, but the property is called `reaction`.
- In `Eden`, `removeExperiment` and `removeModel` test for the classes `experiment` and `model`, and `removeData` for `Data`. The actual class names are `Experiment`, `Ode` or `TimeSeries`, so removing by object does nothing.
- `Ode.simulate_` is defined twice, in `Ode.m` and in `simulate_.m`.

**Compiled solver**

- `extern/odemex/CVode/cv_src` lacks several source files of CVODES (such as `cvodes.c`), so `setupCVode` cannot rebuild the library. The compiled libraries in `extern/odemex/CVode/*/lib` are the only complete copy. They cover Linux, Windows, and Intel Macs, but not Apple Silicon.
