function demo_ukf_dream7()
% DEMO_UKF_DREAM7 End-to-end standalone demo in GNU Octave:
%   1. Simulate a 2-gene GRN (DREAM7 model 1 equations) under two conditions
%      (unperturbed + knock-down of gene 1)
%   2. Estimate promoter strengths (gamma1, gamma2) and protein degradation (k)
%      using the augmented-state UKF (extern/ekfukf + octave/ukf_filter.m)
%   3. Smoke-test standalone UCT / UCB1 tree search (octave/baax_uct.m)

setup_octave();
rand('seed', 42);
randn('seed', 42);

Inc = [0 1; -1 0];   % gene 1 activates gene 2, gene 2 inhibits gene 1
model = dream7_model1(Inc);

% True parameters: [gamma1; gamma2; ki_2_1; ni_2_1; ka_1_2; na_1_2; rho1; rho2; k]
p_true = zeros(model.n_params, 1);
p_true(model.p_idx.gamma) = [2.2; 1.6];
p_true(model.p_idx.ki)    = 1.2;
p_true(model.p_idx.ni)    = 2.0;
p_true(model.p_idx.ka)    = 1.0;
p_true(model.p_idx.na)    = 2.0;
p_true(model.p_idx.rho)   = [1.5; 1.3];
p_true(model.p_idx.k)     = 0.8;

% Estimate 3 unknown parameters (gamma1, gamma2, k); fix the others
est_idx = [model.p_idx.gamma, model.p_idx.k];
pack_params = @(theta) subs_params(p_true, est_idx, theta);

% Two experiments: unperturbed and knock-down of gene 1 (kd(1) = 1)
u1 = model.default_u;
u2 = model.default_u;
u2.kd(1) = 1.0;

rhs1 = @(t, x, theta) model.rhs(t, x, pack_params(theta), u1);
rhs2 = @(t, x, theta) model.rhs(t, x, pack_params(theta), u2);

tspan = (0:0.5:15)';
x0 = [0.1; 0.1; 0.1; 0.1];
sigma_meas = 0.03;   % std dev of additive Gaussian noise

solver = 'lsode';
ode_opts = struct('reltol', 1e-6, 'abstol', 1e-8, 'method', 'adams');

[~, y1_true] = simulate_ode(@(t, x) rhs1(t, x, p_true(est_idx)), tspan, x0, solver, ode_opts);
[~, y2_true] = simulate_ode(@(t, x) rhs2(t, x, p_true(est_idx)), tspan, x0, solver, ode_opts);

y1_obs = y1_true' + sigma_meas * randn(size(y1_true'));
y2_obs = y2_true' + sigma_meas * randn(size(y2_true'));
y1_obs(:, 1) = x0;
y2_obs(:, 1) = x0;

% Configure batch UKF estimation (both experiments merged, matches UKF/run.m)
opts = struct();
opts.mu_param  = [1.0; 2.8; 1.4];        % deliberately perturbed initial guess
opts.P_param   = diag([0.8, 0.8, 0.5]);
opts.p_min     = [0.1; 0.1; 0.1];
opts.p_max     = [10;  10;  5];
opts.sigma_obs = sigma_meas^2;
opts.q_param   = 1e-4;
opts.q_state   = 1e-6;
opts.max_iter  = 8;
opts.solver    = solver;
opts.ode_opts  = ode_opts;
opts.alpha     = 0.5;
opts.beta      = 2.0;
opts.kappa     = [];

fprintf('Running batch UKF estimation (%d experiments, %d passes, solver=%s)...\n', ...
        2, opts.max_iter, solver);
t0 = tic();
[theta_est, P_est, ~, hist] = ukf_estimate_ode({rhs1, rhs2}, {tspan, tspan}, {y1_obs, y2_obs}, opts);
elapsed = toc(t0);

theta_true = p_true(est_idx);
fprintf('Elapsed: %.2f s\n\n', elapsed);
fprintf('%-8s %10s %10s %10s %10s\n', 'Param', 'Init', 'True', 'UKF Est', 'Std');
fprintf('%s\n', repmat('-', 1, 52));
for i = 1:numel(est_idx)
  fprintf('%-8s %10.4f %10.4f %10.4f %10.4f\n', ...
          model.param_names{est_idx(i)}, opts.mu_param(i), theta_true(i), ...
          theta_est(i), sqrt(P_est(i, i)));
end

% Check trajectory RMSE with estimated parameters
[~, y1_fit] = simulate_ode(@(t, x) rhs1(t, x, theta_est), tspan, x0, solver, ode_opts);
[~, y2_fit] = simulate_ode(@(t, x) rhs2(t, x, theta_est), tspan, x0, solver, ode_opts);
rmse1 = sqrt(mean((y1_fit(:) - y1_true(:)).^2));
rmse2 = sqrt(mean((y2_fit(:) - y2_true(:)).^2));
fprintf('\nTrajectory RMSE (unperturbed): %.5f\n', rmse1);
fprintf('Trajectory RMSE (kd gene 1):   %.5f\n', rmse2);

% Smoke test standalone UCT / UCB1 (ported from Baax.m)
fprintf('\nRunning UCT smoke test (4 actions, horizon 3, 500 rollouts)...\n');
target_seq = [2, 4, 1];
reward_fn = @(seq) sum(seq == target_seq) / numel(target_seq) + 0.05 * randn();
t0 = tic();
tree = baax_uct(4, 3, reward_fn, 500, 0.5);
fprintf('UCT elapsed: %.3f s | Target: [%d %d %d] | Best: [%d %d %d] | Nodes: %d\n', ...
        toc(t0), target_seq, tree.best_sequence, numel(tree.nodes));

end

function p = subs_params(p_base, idx, theta)
p = p_base;
p(idx) = theta;
end
