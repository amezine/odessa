# EDEN and ODESSA

Matlab code of Adel Mezine's PhD thesis, *Design of experiments by active learning for the identification of dynamical biological systems* (Université Paris-Saclay, 2016, [NNT 2016SACLE030](https://theses.fr/2016SACLE030), [English translation](https://amezine.github.io/active-learning-biological-systems/)).

This is an archive: the code is as it was left, reorganized and reduced to what the thesis uses. **It has not been run in Matlab since, and it is not complete.** In particular, `UKF.run` calls a method, `filter`, that is not in the sources. See the [known gaps](THESIS_MAP.md#known-gaps) before you rely on anything here.

## Layout

| Folder | Content |
|:--|:--|
| `src/core` | Base classes (`Entity`, `Model`, `Learner`, `Data`...) and time series |
| `src/symbolic` | Symbolic expressions, and their conversion to C and LaTeX |
| `src/biology` | Species, reactions, and networks built from an incidence matrix |
| `src/models` | Differential equation models, state-space models, normal distribution |
| `src/estimation` | Unscented Kalman filter and Nelder-Mead |
| `src/design` | EDEN: experiments and tree search |
| `src/utils` | Small helper functions |
| `extern` | Code by other people: EKF/UKF toolbox, ode_mex with CVODES, bandit policy class, three helpers from Matlab Central |

## Documents

- [THESIS_MAP.md](THESIS_MAP.md): which file goes with which chapter or algorithm, and what is missing.
- [OCTAVE.md](OCTAVE.md): what works and what fails in Octave.
- [CHANGES.md](CHANGES.md): what was removed, moved or edited.
- [LICENSE.md](LICENSE.md): GPL 3 or later, and the licenses of the code by other people.
- [CITATION.cff](CITATION.cff): how to cite.

## Use

In Matlab, from this folder:

```matlab
setup                                % adds src and extern to the path
net = Ode([0 1; -1 0], @hill);       % two genes: 1 activates 2, 2 represses 1
net.simulate(0:0.1:10, [], rand(numel(net.parameter), 1));
```

This example follows the documentation in the code and has not been run. The first simulation compiles the model with CVODES if a C compiler is set up, and falls back to `ode45` otherwise. Both write files in an `odessa` folder in the Matlab user folder. `extern/odemex/doc/Instructions.pdf` explains the compiler setup.

The Statistics Toolbox is needed for `mvnpdf` and `boxplot` (`Normal.plot`, `Normal.density`, `Ode.analyze`).
