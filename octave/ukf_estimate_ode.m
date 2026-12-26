function [param_est, param_cov, state_cov, history] = ukf_estimate_ode(rhs_list, time_list, data_list, opts)
% UKF_ESTIMATE_ODE Estimate ODE parameters with the augmented-state UKF.
%
% Supports single-experiment estimation and multi-experiment batch merging
% (matching src/estimation/@UKF/run.m).
%
% Syntax
%   [param_est, param_cov, state_cov, history] = ukf_estimate_ode(rhs_list, time_list, data_list, opts)
%
% Inputs
%   rhs_list  : function handle @(t, x, p) or cell array of K experiment handles
%   time_list : time vector (1 x T) or cell array of K time vectors
%   data_list : n_state x T matrix (NaN for unobserved entries) or cell array of K matrices
%   opts      : struct with fields:
%                 .mu_param   : P x 1 initial parameter mean (or P x M multi-start)
%                 .P_param    : P x P (or P x 1 diag) initial parameter covariance
%                 .p_min      : P x 1 lower bounds (default: -inf)
%                 .p_max      : P x 1 upper bounds (default: +inf)
%                 .sigma_obs  : scalar variance or cell array of observation variances (default 1e-2)
%                 .q_param    : scalar parameter process noise variance (default 0)
%                 .q_state    : scalar state process noise variance (default 0)
%                 .max_iter   : number of UKF passes over the dataset (default 1)
%                 .solver     : 'lsode' (default), 'ode15s', 'ode45', 'ode23'
%                 .ode_opts   : struct passed to simulate_ode (reltol, abstol)
%                 .alpha, .beta, .kappa : UKF hyperparameters (default 0.5, 2.0, [])
%                 .threshold  : early-stopping threshold in % (default 0 = disabled)

if ~iscell(rhs_list),  rhs_list  = {rhs_list};  end
if ~iscell(time_list), time_list = {time_list}; end
if ~iscell(data_list), data_list = {data_list}; end

n_exp = numel(rhs_list);
assert(numel(data_list) == n_exp, 'ukf_estimate_ode:Mismatch', 'rhs_list and data_list must have same length.');

% Verify all experiments share the same time grid (batch augmented state)
time = time_list{1}(:);
for k = 2:n_exp
  assert(isequal(time_list{k}(:), time), 'ukf_estimate_ode:TimeGrid', ...
         'Batch mode expects identical time grids across experiments.');
end

n_state_each = size(data_list{1}, 1);
n_state = n_exp * n_state_each;
data = vertcat(data_list{:});
assert(size(data, 2) == numel(time), 'ukf_estimate_ode:TimeData', ...
       'Each data matrix must be n_state x numel(time).');

mu_starts = opts.mu_param;
if isvector(mu_starts), mu_starts = mu_starts(:); end
param_dim = size(mu_starts, 1);
n_starts  = size(mu_starts, 2);

p_min = -inf(param_dim, 1);
p_max =  inf(param_dim, 1);
if isfield(opts, 'p_min') && ~isempty(opts.p_min), p_min = opts.p_min(:); end
if isfield(opts, 'p_max') && ~isempty(opts.p_max), p_max = opts.p_max(:); end

sigma_obs = 1e-2;
if isfield(opts, 'sigma_obs'), sigma_obs = opts.sigma_obs; end
q_param = 0;
if isfield(opts, 'q_param'), q_param = opts.q_param; end
q_state = 0;
if isfield(opts, 'q_state'), q_state = opts.q_state; end
max_iter = 1;
if isfield(opts, 'max_iter'), max_iter = opts.max_iter; end
solver = 'lsode';
if isfield(opts, 'solver'), solver = opts.solver; end
ode_opts = struct('method', 'adams');
if isfield(opts, 'ode_opts')
  ode_opts = opts.ode_opts;
  if strcmpi(solver, 'lsode') && ~isfield(ode_opts, 'method')
    ode_opts.method = 'adams';
  end
end
alpha = 0.5;
if isfield(opts, 'alpha'), alpha = opts.alpha; end
beta = 2.0;
if isfield(opts, 'beta'), beta = opts.beta; end
kappa = [];
if isfield(opts, 'kappa'), kappa = opts.kappa; end
threshold = 0;
if isfield(opts, 'threshold'), threshold = opts.threshold; end

if isfield(opts, 'P_param') && ~isempty(opts.P_param)
  P_p0 = opts.P_param;
  if isvector(P_p0)
    if numel(P_p0) == 1
      P_p0 = P_p0 * eye(param_dim);
    else
      P_p0 = diag(P_p0(:));
    end
  end
else
  P_p0 = 0.5 * eye(param_dim);
end

if isfield(opts, 'x0') && ~isempty(opts.x0)
  x0 = opts.x0(:);
else
  x0 = data(:, 1);
  assert(all(~isnan(x0)), 'ukf_estimate_ode:MissingX0', ...
         'Initial state contains NaN; pass opts.x0 explicitly.');
end

if isfield(opts, 'P_state0') && ~isempty(opts.P_state0)
  P_x0 = opts.P_state0;
  if isscalar(P_x0), P_x0 = P_x0 * eye(n_state); end
else
  P_x0 = zeros(n_state);
end

delta_t = diff(time);
T = numel(delta_t);
data_obs = data(:, 2:end);

param_idx = 1:param_dim;
state_idx = param_dim + (1:n_state);
D = param_dim + n_state;
n_sig = 2 * D + 1;

observable = ~isnan(data_obs);
obs_idx = cell(T, 1);
obs_cell = cell(T, 1);
R_cell = cell(T, 1);
for t = 1:T
  obs_idx{t}  = state_idx(observable(:, t));
  obs_cell{t} = data_obs(observable(:, t), t);
  if isa(sigma_obs, 'function_handle')
    R_cell{t} = diag(sigma_obs(obs_cell{t}));
  elseif isscalar(sigma_obs)
    R_cell{t} = sigma_obs * eye(numel(obs_idx{t}));
  else
    R_cell{t} = diag(sigma_obs(observable(:, t), t));
  end
end

Q = blkdiag(q_param * eye(param_dim), q_state * eye(n_state));
min_mat = repmat(p_min, 1, n_sig);
max_mat = repmat(p_max, 1, n_sig);

param_est = zeros(param_dim, n_starts);
param_cov = zeros(param_dim, param_dim, n_starts);
state_cov = zeros(n_state, T + 1, n_starts);
history   = cell(n_starts, 1);

for s = 1:n_starts
  mu_prior = [min(max(mu_starts(:, s), p_min), p_max); x0];
  P_prior  = blkdiag(P_p0, P_x0);

  tr = [0, 0];
  mu_post = [];
  P_post  = [];
  iter_hist = zeros(param_dim, max_iter);

  for it = 1:max_iter
    [mu_post, P_post] = ukf_filter(obs_cell, @state_fct, @obs_fct, Q, R_cell, ...
                                   mu_prior, P_prior, alpha, beta, kappa);
    % Keep parameters inside bounds and carry posterior to next pass (matches UKF/run.m)
    p_next = min(max(mu_post(param_idx, end), p_min), p_max);
    mu_prior(param_idx) = p_next;
    P_prior(param_idx, param_idx) = 0.5 * (P_post(param_idx, param_idx, end) + P_post(param_idx, param_idx, end)');
    iter_hist(:, it) = p_next;

    if threshold > 0
      new_tr = sum(abs(P_post(:)));
      if it == 1
        tr(1) = new_tr;
      elseif it == 2
        tr(2) = new_tr;
      else
        denom = tr(2) - tr(1);
        if denom ~= 0 && (1 - (new_tr - tr(2)) / denom) * 100 < threshold
          iter_hist = iter_hist(:, 1:it);
          break;
        end
        tr(1) = tr(2);
        tr(2) = new_tr;
      end
    end
  end

  param_est(:, s) = mu_prior(param_idx);
  param_cov(:, :, s) = P_prior(param_idx, param_idx);
  state_cov(:, 1, s) = diag(P_x0);
  for t = 1:T
    state_cov(:, t + 1, s) = diag(P_post(state_idx, state_idx, t));
  end
  history{s} = struct('param_per_iter', iter_hist, 'mu_post', mu_post, 'P_post', P_post);
end

  function aug_next = state_fct(aug_prev, t_k)
    aug_prev = real(aug_prev);
    n_cols = size(aug_prev, 2);
    param = min(max(aug_prev(param_idx, :), min_mat(:, 1:n_cols)), max_mat(:, 1:n_cols));
    state = max(aug_prev(state_idx, :), 0);
    dt = delta_t(t_k);
    state_next = zeros(size(state));

    for k = 1:n_exp
      f_k = rhs_list{k};
      idx_k = (1 + (k - 1) * n_state_each):(k * n_state_each);
      for col = 1:n_cols
        p_col = param(:, col);
        x_col = state(idx_k, col);
        [~, y_traj] = simulate_ode(@(tt, xx) f_k(tt, xx, p_col), [0, dt], x_col, solver, ode_opts);
        state_next(idx_k, col) = y_traj(end, :)';
      end
    end

    aug_next = real([param; state_next]);
  end

  function y_obs = obs_fct(aug_state, t_k)
    y_obs = aug_state(obs_idx{t_k}, :);
  end

end
