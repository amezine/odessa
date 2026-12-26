function [p_merged, P_merged, weights] = ukf_merge_models(param_ests, param_covs, scores, mode)
% UKF_MERGE_MODELS Combine multi-start / multi-model UKF parameter estimates (Section 6.2.1.a/b).
%
% Syntax
%   [p_merged, P_merged, weights] = ukf_merge_models(param_ests, param_covs, scores, mode)
%
% Inputs
%   param_ests : P x M matrix of parameter estimates (one column per run/model)
%   param_covs : P x P x M array of posterior covariances (or [] for equal covariance)
%   scores     : 1 x M vector of goodness-of-fit scores (lower is better, e.g. chi2; optional)
%   mode       : 'inv_var' (default, precision-weighted fusion)
%                'score'   (Boltzmann/softmax weighting on scores)
%                'geom'    (geometric mean, matching DREAM7 aggregation analysis)
%
% Outputs
%   p_merged   : P x 1 merged parameter vector
%   P_merged   : P x P merged covariance matrix
%   weights    : 1 x M normalized weights

if nargin < 3, scores = []; end
if nargin < 4 || isempty(mode), mode = 'inv_var'; end

[P, M] = size(param_ests);
if M == 1
  p_merged = param_ests(:, 1);
  if ~isempty(param_covs), P_merged = param_covs(:, :, 1); else, P_merged = zeros(P); end
  weights = 1;
  return;
end

switch lower(mode)
  case 'inv_var'
    if isempty(param_covs)
      weights = ones(1, M) / M;
      p_merged = mean(param_ests, 2);
      P_merged = cov(param_ests');
    else
      prec_sum = zeros(P);
      info_mean = zeros(P, 1);
      tr_inv = zeros(1, M);
      for i = 1:M
        Ci = 0.5 * (param_covs(:, :, i) + param_covs(:, :, i)');
        Ci = Ci + 1e-9 * eye(P);
        invC = inv(Ci);
        prec_sum = prec_sum + invC;
        info_mean = info_mean + invC * param_ests(:, i);
        tr_inv(i) = trace(invC);
      end
      P_merged = inv(prec_sum);
      P_merged = 0.5 * (P_merged + P_merged');
      p_merged = P_merged * info_mean;
      weights = tr_inv / max(sum(tr_inv), eps);
    end

  case 'score'
    assert(~isempty(scores), 'ukf_merge_models:MissingScores', 'scores required for mode=''score''.');
    s = scores(:)';
    s = s - min(s);
    w = exp(-0.5 * s);
    if sum(w) <= 0 || any(~isfinite(w))
      weights = ones(1, M) / M;
    else
      weights = w / sum(w);
    end
    p_merged = param_ests * weights';
    diff_p = bsxfun(@minus, param_ests, p_merged);
    P_merged = diff_p * diag(weights) * diff_p';
    if ~isempty(param_covs)
      for i = 1:M
        P_merged = P_merged + weights(i) * param_covs(:, :, i);
      end
    end

  case 'geom'
    weights = ones(1, M) / M;
    p_pos = max(param_ests, eps);
    p_merged = exp(mean(log(p_pos), 2));
    diff_p = bsxfun(@minus, param_ests, p_merged);
    P_merged = (diff_p * diff_p') / M;

  otherwise
    error('ukf_merge_models:UnknownMode', 'Unknown mode: %s', mode);
end

end
