function val = compute_scores(y_pred, y_obs, metric, sigma)
% COMPUTE_SCORES Objective and evaluation criteria (thesis Section 6.2.1.d + DREAM7).
%
% Syntax
%   val = compute_scores(y_pred, y_obs, metric, sigma)
%
% Inputs
%   y_pred : predicted matrix/vector (NaN entries are ignored)
%   y_obs  : observed matrix/vector (same shape as y_pred; NaN ignored)
%   metric : 'log_rmse'      (default, matches Eden/computeScore.m; higher is better)
%            'chi2'          (weighted SSE; lower is better)
%            'reduced_chi2'  (chi2 / n_obs; lower is better, ~1 is consistent with noise)
%            'ks'            (1-sample KS statistic of standardized residuals vs N(0,1); lower is better)
%            'dream7_dparam' (mean squared log-relative parameter distance; lower is better)
%            'dream7_dprot'  (DREAM7 protein prediction distance; lower is better)
%   sigma  : scalar std dev, array matching y_obs, or function handle @(y) returning std dev.
%            For DREAM7 heteroscedastic noise, pass: @(y) sqrt(0.01 + 0.04 * y.^2).
%            Default: 1.0 (or DREAM7 noise if metric is 'dream7_dprot').

if nargin < 3 || isempty(metric)
  metric = 'log_rmse';
end
if nargin < 4 || isempty(sigma)
  if strcmpi(metric, 'dream7_dprot')
    sigma = @(y) sqrt(0.01 + 0.04 * y.^2);
  else
    sigma = 1.0;
  end
end

yp = y_pred(:);
yo = y_obs(:);
mask = ~isnan(yp) & ~isnan(yo) & isfinite(yp) & isfinite(yo);
yp = yp(mask);
yo = yo(mask);

if isempty(yp)
  switch lower(metric)
    case 'log_rmse', val = -inf;
    otherwise,       val = inf;
  end
  return;
end

if isa(sigma, 'function_handle')
  sig = sigma(yo);
elseif isscalar(sigma)
  sig = sigma * ones(size(yo));
else
  sig = sigma(:);
  sig = sig(mask);
end
sig = max(sig, eps);

switch lower(metric)
  case 'log_rmse'
    % Exact formula from src/design/@Eden/computeScore.m:32
    s = (yp - yo).^2;
    val = -log(max(sqrt(sum(s)) / numel(s), realmin));

  case 'chi2'
    r = (yp - yo) ./ sig;
    val = sum(r.^2);

  case 'reduced_chi2'
    r = (yp - yo) ./ sig;
    val = sum(r.^2) / numel(r);

  case 'ks'
    % Kolmogorov-Smirnov statistic comparing standardized residuals to N(0, 1)
    % Pure Octave (no statistics package required)
    z = sort((yp - yo) ./ sig);
    n = numel(z);
    cdf_emp = (1:n)' / n;
    cdf_emp_prev = (0:(n - 1))' / n;
    cdf_norm = 0.5 * (1 + erf(z / sqrt(2)));
    val = max(max(abs(cdf_emp - cdf_norm)), max(abs(cdf_emp_prev - cdf_norm)));

  case 'dream7_dparam'
    % Mean squared log-ratio distance (DREAM7 / Meyer et al. 2014)
    p_p = max(yp, eps);
    p_t = max(yo, eps);
    val = mean((log(p_p ./ p_t)).^2);

  case 'dream7_dprot'
    % Mean squared noise-normalized prediction error (DREAM7 D_prot)
    val = mean(((yp - yo) ./ sig).^2);

  otherwise
    error('compute_scores:UnknownMetric', 'Unknown metric: %s', metric);
end

end
