function vs = build_version_space(sim_fn, obs_list, p_candidates, opts)
% BUILD_VERSION_SPACE Construct or filter a version space of consistent hypotheses (Algorithm 6).
%
% Syntax
%   vs = build_version_space(sim_fn, obs_list, p_candidates, opts)
%
% Inputs
%   sim_fn       : @(p, exp_id) returning predicted matrix matching obs_list{k}.data
%                  (if obs_list is empty, all candidates are kept uniformly)
%   obs_list     : cell array of observation structs with fields:
%                    .exp_id  (index/identifier passed to sim_fn)
%                    .data    (matrix matching sim_fn output; NaN ignored)
%                    .sigma   (optional; scalar std, matrix, or @(y) handle)
%   p_candidates : P x N matrix of candidate parameter vectors
%   opts         : optional struct with fields:
%                    .metric     : 'reduced_chi2' (default), 'chi2', 'ks', 'log_rmse'
%                    .threshold  : consistency cutoff (lower-is-better metrics; higher for log_rmse)
%                    .max_keep   : maximum number of hypotheses to retain (default 20)
%                    .min_keep   : minimum number of hypotheses to retain (default 5)
%                    .sigma      : fallback noise std or @(y) handle (default 0.1)
%                    .temperature: Boltzmann weight scaling for posterior weights (default 1.0)
%
% Output
%   vs : struct with fields:
%          .params       (P x K matrix of retained hypotheses)
%          .scores       (1 x K scores for retained hypotheses)
%          .all_scores   (1 x N scores for all input candidates)
%          .weights      (1 x K normalized importance/Boltzmann weights)
%          .best_idx     (index into .params of best hypothesis)
%          .best_params  (P x 1 best hypothesis vector)
%          .metric       (metric name used)
%          .n_consistent (number passing threshold before min/max clamping)

if nargin < 4 || isempty(opts)
  opts = struct();
end

metric = 'reduced_chi2';
if isfield(opts, 'metric'), metric = opts.metric; end
max_keep = 20;
if isfield(opts, 'max_keep'), max_keep = opts.max_keep; end
min_keep = 5;
if isfield(opts, 'min_keep'), min_keep = opts.min_keep; end
default_sigma = 0.1;
if isfield(opts, 'sigma'), default_sigma = opts.sigma; end
temperature = 1.0;
if isfield(opts, 'temperature'), temperature = opts.temperature; end

higher_is_better = strcmpi(metric, 'log_rmse');

N = size(p_candidates, 2);
scores = zeros(1, N);

if isempty(obs_list)
  scores(:) = 0;
  n_consistent = N;
  keep_idx = 1:min(N, max_keep);
else
  for i = 1:N
    p = p_candidates(:, i);
    s_acc = 0;
    n_obs_total = 0;
    try
      if strcmpi(metric, 'chi2') || strcmpi(metric, 'reduced_chi2')
        yp_all = [];
        yo_all = [];
        sig_all = [];
        for k = 1:numel(obs_list)
          ob = obs_list{k};
          yp = sim_fn(p, ob.exp_id);
          sig = default_sigma;
          if isfield(ob, 'sigma') && ~isempty(ob.sigma), sig = ob.sigma; end
          yp_v = yp(:); yo_v = ob.data(:);
          m = ~isnan(yp_v) & ~isnan(yo_v) & isfinite(yp_v) & isfinite(yo_v);
          yp_v = yp_v(m); yo_v = yo_v(m);
          if isa(sig, 'function_handle')
            sg_v = sig(yo_v);
          elseif isscalar(sig)
            sg_v = sig * ones(size(yo_v));
          else
            sg_v = sig(:); sg_v = sg_v(m);
          end
          yp_all = [yp_all; yp_v];
          yo_all = [yo_all; yo_v];
          sig_all = [sig_all; sg_v];
        end
        scores(i) = compute_scores(yp_all, yo_all, metric, sig_all);
      else
        for k = 1:numel(obs_list)
          ob = obs_list{k};
          yp = sim_fn(p, ob.exp_id);
          sig = default_sigma;
          if isfield(ob, 'sigma') && ~isempty(ob.sigma), sig = ob.sigma; end
          sc = compute_scores(yp, ob.data, metric, sig);
          cnt = nnz(~isnan(ob.data(:)) & ~isnan(yp(:)));
          s_acc = s_acc + sc * cnt;
          n_obs_total = n_obs_total + cnt;
        end
        if n_obs_total > 0
          scores(i) = s_acc / n_obs_total;
        else
          scores(i) = iff_val(higher_is_better, -inf, inf);
        end
      end
    catch
      scores(i) = iff_val(higher_is_better, -inf, inf);
    end
  end

  if higher_is_better
    [~, order] = sort(scores, 'descend');
    if isfield(opts, 'threshold') && ~isempty(opts.threshold)
      consistent = order(scores(order) >= opts.threshold);
    else
      consistent = order;
    end
  else
    [~, order] = sort(scores, 'ascend');
    if isfield(opts, 'threshold') && ~isempty(opts.threshold)
      consistent = order(scores(order) <= opts.threshold);
    else
      consistent = order;
    end
  end

  n_consistent = numel(consistent);
  if n_consistent == 0
    keep_idx = order(1:min(N, min_keep));
  elseif n_consistent < min_keep
    keep_idx = order(1:min(N, min_keep));
  elseif n_consistent > max_keep
    keep_idx = consistent(1:max_keep);
  else
    keep_idx = consistent;
  end
end

kept_scores = scores(keep_idx);
if isempty(obs_list) || all(~isfinite(kept_scores))
  weights = ones(1, numel(keep_idx)) / numel(keep_idx);
else
  if higher_is_better
    shifted = (kept_scores - max(kept_scores)) / max(temperature, eps);
  else
    shifted = -(kept_scores - min(kept_scores)) / max(temperature, eps);
  end
  w = exp(shifted);
  if sum(w) > 0 && all(isfinite(w))
    weights = w / sum(w);
  else
    weights = ones(1, numel(keep_idx)) / numel(keep_idx);
  end
end

vs = struct();
vs.params       = p_candidates(:, keep_idx);
vs.scores       = kept_scores;
vs.all_scores   = scores;
vs.weights      = weights;
vs.best_idx     = 1;
if higher_is_better
  [~, vs.best_idx] = max(kept_scores);
else
  [~, vs.best_idx] = min(kept_scores);
end
vs.best_params  = vs.params(:, vs.best_idx);
vs.metric       = metric;
vs.n_consistent = n_consistent;

end

function out = iff_val(cond, a, b)
if cond, out = a; else, out = b; end
end
