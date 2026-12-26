function [mu_post, P_post] = ukf_filter(obs_cell, state_fct, obs_fct, Q, R_cell, mu_prior, P_prior, alpha, beta, kappa)
% UKF_FILTER Predict/update loop missing from src/estimation/@UKF/run.m.
%
% Uses extern/ekfukf/ukf_predict1.m and ukf_update1.m directly.
%
% Syntax
%   [mu_post, P_post] = ukf_filter(obs_cell, state_fct, obs_fct, Q, R_cell, mu_prior, P_prior, alpha, beta, kappa)
%
% Inputs
%   obs_cell  : T x 1 cell array of observation vectors y_t (may be empty if unobserved)
%   state_fct : @(X, t_k) propagating D x (2D+1) sigma points from t_{k-1} to t_k
%   obs_fct   : @(X, t_k) mapping D x (2D+1) sigma points to observed subspace at t_k
%   Q         : D x D process noise covariance
%   R_cell    : T x 1 cell array of measurement noise covariances (matching obs_cell{t})
%   mu_prior  : D x 1 initial augmented state mean
%   P_prior   : D x D initial augmented state covariance
%   alpha, beta, kappa : UKF scaling parameters (optional; defaults match UKF.m: 0.5, 2, [])
%
% Outputs
%   mu_post   : D x T matrix of filtered posterior means
%   P_post    : D x D x T array of filtered posterior covariances

if nargin < 8, alpha = 0.5; end
if nargin < 9, beta  = 2.0; end
if nargin < 10, kappa = []; end

D = numel(mu_prior);
T = numel(obs_cell);

mu_post = zeros(D, T);
P_post  = zeros(D, D, T);

M = mu_prior(:);
P = P_prior;

for t = 1:T
  % Prediction step
  [M, P] = ukf_predict1(M, P, state_fct, Q, t, alpha, beta, kappa);
  % Symmetrize to reduce numerical drift before Cholesky in update
  P = 0.5 * (P + P');

  % Measurement update step (skip if no observations at time t)
  y_t = obs_cell{t};
  if ~isempty(y_t)
    R_t = R_cell{t};
    [M, P] = ukf_update1(M, P, y_t, obs_fct, R_t, t, alpha, beta, kappa);
    P = 0.5 * (P + P');
  end

  mu_post(:, t)   = M;
  P_post(:, :, t) = P;
end

end
