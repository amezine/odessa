# Changes from the original sources

The original folder, `odessa`, was not modified. The code in this archive is identical to it, apart from comments, text encoding and the edits below. This was checked by comparing every file without its comment lines.

## Edits to the code

| File | Edit | Reason |
|:--|:--|:--|
| `src/core/@Data/Data.m` | Removed the methods `normalize`, `standardize` and `center` | The thesis does not use them, and they came from the SpaSM toolbox, whose license is not in the sources |
| `src/models/@Ode/Ode.m`, `src/symbolic/@State/State.m` | Removed the method `texplot` | The equation viewer was removed. `toTex` still gives the LaTeX |
| `setup.m` | New, replaces `install.m` and `uninstall.m` | No questions, and nothing saved to the path |

`CQuantity.m` moved into a class folder, `@CQuantity`, and `Policy.m` into `+policy/@Policy`. Matlab treats them in the same way, and Octave needs it for `Policy.m`.

All `.m` files are now in UTF-8 with Unix line endings. Some were in Latin-1.

The license notices in `src` moved to [LICENSE.md](LICENSE.md), which lists the exceptions.

## New layout

| Original | Archive |
|:--|:--|
| `odessa/Abstract`, `odessa/Data` | `src/core` |
| `odessa/General/Symbolic` | `src/symbolic` |
| `odessa/Biology`, `odessa/General/Symbolic/Network Constructor` | `src/biology` |
| `odessa/Model/Dynamical System`, `odessa/Model/Distribution` | `src/models` |
| `odessa/Learner` | `src/estimation`, and `src/design/@Eden` |
| `odessa/Model/Experimental Design` | `src/design` |
| Rest of `odessa/General` | `src/utils`, and `extern/matlabcentral` for the code by other people |

Folder names no longer contain spaces.

## Removed

| Removed | Reason |
|:--|:--|
| `Lokin`, `OkvarBoost`, `Tigress`, `Okvar`, `GeneNet`, `Gene`, `SteadyState`, and their statistics and kernel functions | Network inference: related work, not in the thesis |
| `CKF` | Cubature Kalman filter, not in the thesis. Its `run` can help to restore `UKF.filter` |
| `Sde`, `StateSpace`, `GaussianMixture`, `MDP`, `Simulation` | Not used by the thesis. `GaussianMixture` and `MDP` were empty shells, and `StateSpace` was a second version of `SSM` |
| `circadian_clock_0`, `circadian_clock_1` | Circadian clock models, which need the missing class `Oligomer` |
| `hill2`, `ssystem` | Variants not used in the thesis |
| Conversion to R, `texquantities` | Not used. `texquantities` needs a missing class |
| Editors, tables, equation viewer, graph drawing and layouts (`Graphics`, `uiSimulate`, `uiLearn`...) | Interactive tools, not needed for the results |
| `help/`, `ressources/`, `obj.m`, `Contents.m` | Generated pages, icons, a generated model, an outdated index |
| `extern/ekfukf`: demos, manual, and the filters that `UKF` does not call | Available from the authors |
| `extern/mabandits`: everything except `Policy.m` and the README | `Baax` only uses that class |
| `extern/odemex`: IDA solver | The code never selects it |
