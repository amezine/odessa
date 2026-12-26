function reward = reward_functions(exp_seq, vs, cache_preds, opts)
% REWARD_FUNCTIONS Active-learning reward functions for UCT (thesis Algorithms 8-10).
%
% Operates on precomputed version-space predictions cache_preds{exp_id}
% (each entry is M_obs x K_hyp matrix) so MCTS rollouts evaluate in microseconds.
%
% Syntax
%   reward = reward_functions(exp_seq, vs, cache_preds, opts)
%
% Inputs
%   exp_seq     : vector of candidate experiment indices selected in a rollout
%   vs          : version space struct from build_version_space (uses .params, .weights)
%   cache_preds : cell array where cache_preds{e} is (n_obs_e x K_hyp) matrix
%                 of simulated observations under experiment e for every hypothesis in vs
%   opts        : optional struct with fields:
%                   .type        : 'disagreement' (default, Alg. 8: QBC predictive variance)
%                                  'vs_shrinkage' (Alg. 9: expected version-space elimination)
%                                  'param_info'   (Alg. 10: A-/D-opt proxy via log-det of info matrix)
%                   .noise_var   : cell array of noise variance vectors per experiment, or scalar (default 0.04)
%                   .surrogate_k : optional fixed surrogate hypothesis index in 1..K_hyp
%                   .costs       : optional vector of experiment costs
%                   .budget      : optional budget cap (returns 0 if cost exceeded)

if nargin < 4 || isempty(opts)
  opts = struct();
end

if isempty(exp_seq)
  reward = 0;
  return;
end

rtype = 'disagreement';
if isfield(opts, 'type'), rtype = opts.type; end

if isfield(opts, 'budget') && isfield(opts, 'costs')
  if sum(opts.costs(exp_seq)) > opts.budget
    reward = 0;
    return;
  end
end

K = size(vs.params, 2);
if K <= 1
  reward = 0;
  return;
end

if isfield(vs, 'weights') && numel(vs.weights) == K
  w = vs.weights(:)';
  w = w / sum(w);
else
  w = ones(1, K) / K;
end

noise_var = 0.04;
if isfield(opts, 'noise_var'), noise_var = opts.noise_var; end

% Stack predicted observations for unique experiments in sequence
u_seq = unique(exp_seq);
Y_stack = [];
var_stack = [];
for i = 1:numel(u_seq)
  e = u_seq(i);
  Ye = cache_preds{e};
  Y_stack = [Y_stack; Ye];
  if iscell(noise_var)
    ve = noise_var{e}(:);
  elseif isscalar(noise_var)
    ve = noise_var * ones(size(Ye, 1), 1);
  else
    ve = noise_var(:);
  end
  var_stack = [var_stack; ve];
end
var_stack = max(var_stack, eps);

switch lower(rtype)
  case 'disagreement'
    % Algorithm 8 style: SNR-weighted predictive variance (Query-by-Committee)
    mu = Y_stack * w';
    diff2 = (Y_stack - mu).^2;
    snr_var = (diff2 * w') ./ var_stack;
    reward = mean(snr_var);

  case 'vs_shrinkage'
    % Algorithm 9 style: expected fraction of hypotheses eliminated under a sampled surrogate
    if isfield(opts, 'surrogate_k') && ~isempty(opts.surrogate_k)
      sk = opts.surrogate_k;
    else
      sk = sample_discrete(w);
    end
    y_surr = Y_stack(:, sk) + sqrt(var_stack) .* randn(size(var_stack));
    chi2_red = mean(((Y_stack - y_surr).^2) ./ var_stack, 1);
    % Soft elimination probability relative to chi2 threshold
    p_elim = 1 - exp(-0.5 * max(chi2_red - 1.0, 0));
    reward = sum(w .* p_elim);

  case 'param_info'
    % Algorithm 10 style: Bayesian mutual information / D-optimality proxy
    % log det(I + Sigma_y_noise^{-1} * Cov_vs(Y)) captures joint parameter+output info gain
    mu = Y_stack * w';
    Yc = bsxfun(@minus, Y_stack, mu);
    % Standardize by sqrt(noise_var) and weight by sqrt(w)
    Z = bsxfun(@times, bsxfun(@rdivide, Yc, sqrt(var_stack)), sqrt(w));
    % Gram matrix trick: det(I_m + Z*Z') == det(I_K + Z'*Z), tiny K x K!
    G = eye(K) + (Z' * Z);
    G = 0.5 * (G + G');
    reward = 0.5 * sum(log(max(eig(G), realmin)));

  otherwise
    error('reward_functions:UnknownType', 'Unknown reward type: %s', rtype);
end

if ~isfinite(reward)
  reward = 0;
end

end

function idx = sample_discrete(w)
u = rand();
cw = cumsum(w);
idx = find(u <= cw, 1);
if isempty(idx)
  idx = numel(w);
end
end
