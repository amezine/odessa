% BENCHMARK_SOLVERS Compare Octave ODE solvers on DREAM7 model 1 GRNs.
%
% Benchmarks:
%   - lsode ('stiff' / BDF, compiled Fortran ODEPACK)
%   - lsode ('adams' / non-stiff, compiled Fortran ODEPACK)
%   - ode15s (compiled SUNDIALS IDA)
%   - ode45  (pure m-file Dormand-Prince)
%   - ode23  (pure m-file Bogacki-Shampine)

setup_octave();

configs = {
  struct('name', '2-gene GRN (4 states, 2 edges)', ...
         'Inc', [0 1; -1 0], ...
         'tspan', (0:0.2:20)', ...
         'dt_short', 0.5, ...
         'n_short', 200), ...
  struct('name', '5-gene GRN (10 states, 7 edges)', ...
         'Inc', [0 1 0 0 0; 0 0 -1 0 0; 1 0 0 1 0; 0 -1 0 0 1; -1 0 0 0 0], ...
         'tspan', (0:0.2:20)', ...
         'dt_short', 0.5, ...
         'n_short', 200)
};

solvers = {
  struct('label', 'lsode-stiff (ODEPACK)', 'name', 'lsode',  'opts', struct('reltol', 1e-6, 'abstol', 1e-8, 'method', 'stiff')), ...
  struct('label', 'lsode-adams (ODEPACK)', 'name', 'lsode',  'opts', struct('reltol', 1e-6, 'abstol', 1e-8, 'method', 'adams')), ...
  struct('label', 'ode15s (SUNDIALS IDA)', 'name', 'ode15s', 'opts', struct('reltol', 1e-6, 'abstol', 1e-8)), ...
  struct('label', 'ode45 (m-file RK45)',   'name', 'ode45',  'opts', struct('reltol', 1e-6, 'abstol', 1e-8)), ...
  struct('label', 'ode23 (m-file RK23)',   'name', 'ode23',  'opts', struct('reltol', 1e-6, 'abstol', 1e-8))
};

for ci = 1:numel(configs)
  cfg = configs{ci};
  model = dream7_model1(cfg.Inc);
  M = model.M;
  u = model.default_u;

  % Deterministic parameter values
  p = zeros(model.n_params, 1);
  p(model.p_idx.gamma) = 1.5 + 0.3 * (1:M)';
  p(model.p_idx.ki)    = 1.0;
  p(model.p_idx.ni)    = 2.0;
  p(model.p_idx.ka)    = 1.0;
  p(model.p_idx.na)    = 2.0;
  p(model.p_idx.rho)   = 1.2 + 0.1 * (1:M)';
  p(model.p_idx.k)     = 0.8;

  x0 = 0.2 * ones(model.n_states, 1);
  rhs = @(t, x) model.rhs(t, x, p, u);

  % Tight-tolerance reference
  ref_opts = struct('reltol', 1e-10, 'abstol', 1e-12, 'method', 'stiff');
  [~, y_ref] = simulate_ode(rhs, cfg.tspan, x0, 'lsode', ref_opts);

  fprintf('\n=== %s ===\n', cfg.name);
  fprintf('%-24s %12s %12s %12s\n', 'Solver', '100-pt (ms)', sprintf('%dx dt (ms)', cfg.n_short), 'Max |err|');
  fprintf('%s\n', repmat('-', 1, 64));

  for si = 1:numel(solvers)
    sv = solvers{si};
    % Warmup
    simulate_ode(rhs, cfg.tspan, x0, sv.name, sv.opts);

    % Single trajectory (averaged over 20 runs for stable timing)
    n_rep = 20;
    t0 = tic();
    for r = 1:n_rep
      [~, y] = simulate_ode(rhs, cfg.tspan, x0, sv.name, sv.opts);
    end
    t_long_ms = 1000 * toc(t0) / n_rep;
    max_err = max(abs(y(:) - y_ref(:)));

    % Short UKF-style sigma-point batch
    t0 = tic();
    for r = 1:cfg.n_short
      simulate_ode(rhs, [0, cfg.dt_short], x0, sv.name, sv.opts);
    end
    t_short_ms = 1000 * toc(t0);

    fprintf('%-24s %12.2f %12.1f %12.2e\n', sv.label, t_long_ms, t_short_ms, max_err);
  end
end
