function results = demo_dream7_active_learning()
% DEMO_DREAM7_ACTIVE_LEARNING End-to-end DREAM7 active-learning demonstration in Octave.
%
% Uses lsode-adams throughout and runs two checks:
%   1. DREAM7 Model 1 full-scale verification (9 genes, 18 states, 13 edges, 45 params)
%      under WT, KO, KD, and RBS-down perturbations with exact DREAM7 noise & costs.
%   2. Closed-loop active learning benchmark on a 3-gene IFFL network under a
%      DREAM7 credit budget:
%        - Builds initial version space (Algorithm 6) from WT low-res microarray
%        - Compares UCT (baax_uct_budget + param_info reward, Alg. 10) vs. Random
%        - Tracks D_param, D_prot (prediction on held-out perturbation), and VS size
%        - Refines parameter estimate with batch UKF (lsode-adams) and heteroscedastic R

setup_octave();
rand('seed', 7);
randn('seed', 7);

ode_opts = struct('reltol', 1e-6, 'abstol', 1e-8, 'method', 'adams');

% =========================================================================
% Part 1: Full-scale DREAM7 Model 1 verification (9 genes, 45 parameters)
% =========================================================================
fprintf('=== Part 1: DREAM7 Model 1 Scale Verification (9 genes, 45 params) ===\n');
spec9 = dream7_experiments('benchmark_9gene', struct('t_end', 20));
m9 = spec9.model;
fprintf('States: %d | Edges: %d (A=%d, I=%d) | Params: %d | Candidate experiments: %d\n', ...
        m9.n_states, m9.nA + m9.nI, m9.nA, m9.nI, m9.n_params, numel(spec9.experiments));

t0 = tic();
[~, y9_wt] = simulate_ode(@(t, x) m9.rhs(t, x, spec9.p_true, m9.default_u), ...
                          spec9.tspan_full, spec9.x0, 'lsode', ode_opts);
exp_ko = spec9.experiments{find(cellfun(@(e) strcmp(e.pert_type, 'ko') && strcmp(e.assay_type, 'fluor_2p'), spec9.experiments), 1)};
[~, y9_ko] = simulate_ode(@(t, x) m9.rhs(t, x, spec9.p_true, exp_ko.u), ...
                          spec9.tspan_full, spec9.x0, 'lsode', ode_opts);
exp_kd = spec9.experiments{find(cellfun(@(e) strcmp(e.pert_type, 'kd') && strcmp(e.assay_type, 'micro_low'), spec9.experiments), 1)};
[~, y9_kd] = simulate_ode(@(t, x) m9.rhs(t, x, spec9.p_true, exp_kd.u), ...
                          spec9.tspan_full, spec9.x0, 'lsode', ode_opts);
exp_rbs = spec9.experiments{find(cellfun(@(e) strcmp(e.pert_type, 'rbs') && strcmp(e.assay_type, 'micro_high'), spec9.experiments), 1)};
[~, y9_rbs] = simulate_ode(@(t, x) m9.rhs(t, x, spec9.p_true, exp_rbs.u), ...
                           spec9.tspan_full, spec9.x0, 'lsode', ode_opts);
t9_ms = 1000 * toc(t0);

y9_obs_kd = spec9.observe_fn(y9_kd, exp_kd, true);
y9_obs_ko = spec9.observe_fn(y9_ko, exp_ko, true);
fprintf('4x 9-gene simulations (WT/KO/KD/RBS) in %.1f ms (lsode-adams)\n', t9_ms);
fprintf('Example costs: %s=%d | %s=%d | %s=%d\n', ...
        exp_ko.name, exp_ko.cost, exp_kd.name, exp_kd.cost, exp_rbs.name, exp_rbs.cost);
fprintf('Noisy obs shapes: %s=%dx%d, %s=%dx%d (finite=%d)\n\n', ...
        exp_kd.name, size(y9_obs_kd, 1), size(y9_obs_kd, 2), ...
        exp_ko.name, size(y9_obs_ko, 1), size(y9_obs_ko, 2), ...
        all(isfinite(y9_obs_kd(:))) && all(isfinite(y9_obs_ko(:))));

% =========================================================================
% Part 2: Closed-loop Active Learning (UCT + Version Space + UKF)
% =========================================================================
fprintf('=== Part 2: DREAM7-style Active Learning (3-gene IFFL, budget=3500) ===\n');
spec = dream7_experiments('compact_3gene', struct('t_end', 16));
m = spec.model;
n_exp = numel(spec.experiments);

% Estimate 5 key parameters (3 promoter strengths + 1 activation Kd + shared k)
est_idx = [m.p_idx.gamma, m.p_idx.ka(1), m.p_idx.k];
theta_true = spec.p_true(est_idx);
lb = [0.3; 0.3; 0.3; 0.2; 0.2];
ub = [4.0; 4.0; 4.0; 3.0; 2.5];
pack = @(th) subs_p(spec.p_true, est_idx, th);

% Held-out evaluation experiment: RBS-down on gene 2, observe all proteins
test_u = m.default_u;
test_u.oe(2) = -0.9;
[~, y_test_full] = simulate_ode(@(t, x) m.rhs(t, x, spec.p_true, test_u), ...
                                spec.tspan_full, spec.x0, 'lsode', ode_opts);
y_test_true = y_test_full(:, (m.M + 1):(2 * m.M))';

% Identify unique perturbations (10 total vs 50 experiments -> 5x faster!)
pert_keys = cellfun(@(e) sprintf('%s_%d', e.pert_type, e.target_gene), spec.experiments, 'UniformOutput', false);
[unique_perts, ~, exp_to_pert] = unique(pert_keys);
n_perts = numel(unique_perts);

% Pre-simulate ground-truth trajectories for each unique perturbation
y_true_pert = cell(n_perts, 1);
pert_u = cell(n_perts, 1);
for pi = 1:n_perts
  e_rep = find(exp_to_pert == pi, 1);
  pert_u{pi} = spec.experiments{e_rep}.u;
  [~, y_true_pert{pi}] = simulate_ode(@(t, x) m.rhs(t, x, spec.p_true, pert_u{pi}), ...
                                      spec.tspan_full, spec.x0, 'lsode', ode_opts);
end
y_true_all = cell(n_exp, 1);
for e = 1:n_exp
  y_true_all{e} = y_true_pert{exp_to_pert(e)};
end

% Initial dataset: free/initial WT low-res microarray (as in DREAM7)
wt_idx = find(cellfun(@(e) strcmp(e.pert_type, 'wt') && strcmp(e.assay_type, 'micro_low'), spec.experiments), 1);
init_obs = spec.observe_fn(y_true_all{wt_idx}, spec.experiments{wt_idx}, true);

% Fixed candidate pool for version space (so UCT vs Random start identically)
n_pool = 60;
p_pool = bsxfun(@plus, lb, bsxfun(@times, (ub - lb), rand(numel(est_idx), n_pool)));

% Precompute predictions per unique perturbation, then slice per assay
fprintf('Precomputing %d hypotheses x %d unique perturbations (%d experiments)...\n', ...
        n_pool, n_perts, n_exp);
t0 = tic();
pert_preds = cell(n_perts, 1);
for pi = 1:n_perts
  Yp = cell(n_pool, 1);
  for i = 1:n_pool
    [~, yi] = simulate_ode(@(t, x) m.rhs(t, x, pack(p_pool(:, i)), pert_u{pi}), ...
                           spec.tspan_full, spec.x0, 'lsode', ode_opts);
    Yp{i} = yi;
  end
  pert_preds{pi} = Yp;
end
pool_preds = cell(n_exp, 1);
noise_vars = cell(n_exp, 1);
for e = 1:n_exp
  exp_def = spec.experiments{e};
  Yp = pert_preds{exp_to_pert(e)};
  n_obs_e = numel(exp_def.obs_states) * numel(exp_def.t_idx);
  Ye = zeros(n_obs_e, n_pool);
  for i = 1:n_pool
    yi_sub = spec.observe_fn(Yp{i}, exp_def, false);
    Ye(:, i) = yi_sub(:);
  end
  pool_preds{e} = Ye;
  noise_vars{e} = spec.noise_var_fn(y_true_all{e}(exp_def.t_idx, exp_def.obs_states)');
  noise_vars{e} = noise_vars{e}(:);
end
fprintf('Precompute elapsed: %.2f s\n', toc(t0));

% Compare UCT (param_info reward) vs Random over 3500-credit budget
budget = 3500;
sim_fn = @(th, e) reshape_obs(p_pool, th, pool_preds{e}, spec.experiments{e});

% Initial version space using WT observation
obs0 = {struct('exp_id', wt_idx, 'data', init_obs, 'sigma', spec.noise_std_fn)};
vs_opts = struct('metric', 'reduced_chi2', 'threshold', 2.5, 'max_keep', 25, 'min_keep', 5, 'temperature', 0.5);
vs0 = build_version_space(sim_fn, obs0, p_pool, vs_opts);

% UCT active selection (excluding initial WT microarray)
avail_mask = true(1, n_exp);
avail_mask(wt_idx) = false;
avail_idx = find(avail_mask);
avail_costs = spec.costs(avail_idx);

% Build index-remapped cache for the retained version space
[~, vs_pool_idx] = ismember(vs0.params', p_pool', 'rows');
vs_preds = cell(numel(avail_idx), 1);
vs_nvars = cell(numel(avail_idx), 1);
for a = 1:numel(avail_idx)
  e = avail_idx(a);
  vs_preds{a} = pool_preds{e}(:, vs_pool_idx);
  vs_nvars{a} = noise_vars{e};
end

r_opts = struct('type', 'param_info', 'noise_var', {vs_nvars});
reward_fn = @(seq) reward_functions(seq, vs0, vs_preds, r_opts);

fprintf('\nRunning budget-aware UCT (budget=%d, %d actions, 600 rollouts)...\n', budget, numel(avail_idx));
t0 = tic();
tree = baax_uct_budget(avail_costs, budget, reward_fn, 600, 0.5, false);
uct_seq = avail_idx(tree.best_sequence);
fprintf('UCT elapsed: %.2f s | Cost: %d/%d | Best reward (info gain): %.3f\n', ...
        toc(t0), tree.best_cost, budget, tree.best_reward);
fprintf('Selected experiments:\n');
for k = 1:numel(uct_seq)
  e = uct_seq(k);
  fprintf('  %d. %-24s (cost=%d)\n', k, spec.experiments{e}.name, spec.experiments{e}.cost);
end

% Compare against 20 random budget-feasible experiment sets
rand('seed', 123);
randn('seed', 123);
obs_uct = obs0;
for k = 1:numel(uct_seq)
  e = uct_seq(k);
  obs_uct{end + 1} = struct('exp_id', e, 'data', spec.observe_fn(y_true_all{e}, spec.experiments{e}, true), ...
                            'sigma', spec.noise_std_fn);
end
vs_uct = build_version_space(sim_fn, obs_uct, p_pool, vs_opts);

% Evaluate UCT merged estimate vs Random average
dparam_uct = compute_scores(vs_uct.best_params, theta_true, 'dream7_dparam');
[~, yt_uct] = simulate_ode(@(t, x) m.rhs(t, x, pack(vs_uct.best_params), test_u), ...
                           spec.tspan_full, spec.x0, 'lsode', ode_opts);
dprot_uct = compute_scores(yt_uct(:, (m.M + 1):(2 * m.M))', y_test_true, 'dream7_dprot', spec.noise_std_fn);

n_rand_trials = 10;
dparam_rnd = zeros(1, n_rand_trials);
dprot_rnd  = zeros(1, n_rand_trials);
n_cons_rnd = zeros(1, n_rand_trials);
for tr = 1:n_rand_trials
  rem_b = budget;
  cand = avail_idx;
  obs_r = obs0;
  while true
    elig = cand(spec.costs(cand) <= rem_b);
    if isempty(elig), break; end
    pick = elig(randi(numel(elig)));
    obs_r{end + 1} = struct('exp_id', pick, 'data', spec.observe_fn(y_true_all{pick}, spec.experiments{pick}, true), ...
                            'sigma', spec.noise_std_fn);
    rem_b = rem_b - spec.costs(pick);
    cand = setdiff(cand, pick);
  end
  vs_r = build_version_space(sim_fn, obs_r, p_pool, vs_opts);
  dparam_rnd(tr) = compute_scores(vs_r.best_params, theta_true, 'dream7_dparam');
  [~, yt_r] = simulate_ode(@(t, x) m.rhs(t, x, pack(vs_r.best_params), test_u), ...
                           spec.tspan_full, spec.x0, 'lsode', ode_opts);
  dprot_rnd(tr) = compute_scores(yt_r(:, (m.M + 1):(2 * m.M))', y_test_true, 'dream7_dprot', spec.noise_std_fn);
  n_cons_rnd(tr) = vs_r.n_consistent;
end

fprintf('\n=== Version-Space Comparison (budget=%d) ===\n', budget);
fprintf('%-16s %12s %12s %14s\n', 'Strategy', 'D_param', 'D_prot', 'VS consistent');
fprintf('%s\n', repmat('-', 1, 56));
fprintf('%-16s %12.4f %12.4f %14d\n', 'UCT (param_info)', dparam_uct, dprot_uct, vs_uct.n_consistent);
fprintf('%-16s %12.4f %12.4f %14.1f\n', 'Random (mean)', mean(dparam_rnd), mean(dprot_rnd), mean(n_cons_rnd));

% Refine UCT's best hypothesis using online sequential UKF (keeps augmented state small!)
fprintf('\nRefining UCT selection with sequential UKF (lsode-adams, heteroscedastic noise)...\n');
selected_all = [wt_idx, uct_seq];
n_sel = numel(selected_all);
t0 = tic();
theta_ukf = vs_uct.best_params;
P_ukf = diag(0.2 * ones(numel(est_idx), 1));
for pass = 1:2
  for k = 1:n_sel
    e = selected_all(k);
    ed = spec.experiments{e};
    dmat = nan(m.n_states, numel(spec.tspan_full));
    dmat(:, 1) = spec.x0;
    dmat(ed.obs_states, ed.t_idx) = obs_uct{k}.data;

    ukf_opts = struct();
    ukf_opts.mu_param  = theta_ukf;
    ukf_opts.P_param   = P_ukf;
    ukf_opts.p_min     = lb;
    ukf_opts.p_max     = ub;
    ukf_opts.sigma_obs = spec.noise_var_fn;   % DREAM7 heteroscedastic variance
    ukf_opts.q_param   = 1e-4;
    ukf_opts.q_state   = 1e-6;
    ukf_opts.max_iter  = 1;
    ukf_opts.solver    = 'lsode';
    ukf_opts.ode_opts  = ode_opts;
    ukf_opts.x0        = spec.x0;

    [theta_ukf, P_ukf] = ukf_estimate_ode(@(t, x, th) m.rhs(t, x, pack(th), ed.u), ...
                                          spec.tspan_full, dmat, ukf_opts);
  end
end
ukf_time = toc(t0);

dparam_ukf = compute_scores(theta_ukf, theta_true, 'dream7_dparam');
[~, yt_ukf] = simulate_ode(@(t, x) m.rhs(t, x, pack(theta_ukf), test_u), ...
                           spec.tspan_full, spec.x0, 'lsode', ode_opts);
dprot_ukf = compute_scores(yt_ukf(:, (m.M + 1):(2 * m.M))', y_test_true, 'dream7_dprot', spec.noise_std_fn);

fprintf('UKF elapsed: %.2f s | D_param: %.4f -> %.4f | D_prot: %.4f -> %.4f\n', ...
        ukf_time, dparam_uct, dparam_ukf, dprot_uct, dprot_ukf);
fprintf('%-10s %10s %10s %10s %10s\n', 'Param', 'VS Best', 'True', 'UKF Est', 'Std');
fprintf('%s\n', repmat('-', 1, 52));
for i = 1:numel(est_idx)
  fprintf('%-10s %10.4f %10.4f %10.4f %10.4f\n', ...
          m.param_names{est_idx(i)}, vs_uct.best_params(i), theta_true(i), ...
          theta_ukf(i), sqrt(max(P_ukf(i, i), 0)));
end

results = struct('dparam_uct', dparam_uct, 'dprot_uct', dprot_uct, ...
                 'dparam_ukf', dparam_ukf, 'dprot_ukf', dprot_ukf, ...
                 'dparam_rnd', mean(dparam_rnd), 'dprot_rnd', mean(dprot_rnd), ...
                 'uct_seq', uct_seq, 'theta_ukf', theta_ukf, 'theta_true', theta_true);

end

function p = subs_p(p_base, idx, th)
p = p_base;
p(idx) = th;
end

function Y = reshape_obs(p_pool, th, Ye, exp_def)
[~, idx] = ismember(th', p_pool', 'rows');
assert(idx > 0, 'reshape_obs:NotFound', 'Candidate not found in precomputed pool.');
Y = reshape(Ye(:, idx), numel(exp_def.obs_states), numel(exp_def.t_idx));
end
