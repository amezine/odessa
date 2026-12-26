function spec = dream7_experiments(Inc_or_preset, opts)
% DREAM7_EXPERIMENTS Build DREAM7 Model 1 network, perturbations, costs, and noise model.
%
% Based on Meyer et al., BMC Systems Biology 2014 (PMC3927870) and the thesis
% mapping in THESIS_MAP.md (Section 7.3).
%
% Syntax
%   spec = dream7_experiments(Inc_or_preset, opts)
%
% Inputs
%   Inc_or_preset : M x M incidence matrix (e.g., exact 9-gene topology from
%                   Synapse syn2821735 Additional file 1), OR:
%                     'benchmark_9gene' : 9 genes, 18 states, 13 edges, 45 parameters
%                                         (matches DREAM7 Model 1 dimensions; placeholder
%                                         topology until Synapse matrix is supplied)
%                     'compact_3gene'   : 3-gene incoherent feed-forward loop (6 states,
%                                         3 edges, 13 parameters) for fast demos
%   opts          : optional struct:
%                     .t_end          (default 20, non-dimensional mRNA half-life units)
%                     .include_gelshift (default false)
%                     .protein_pairs  (K x 2 array of protein indices for fluorescence assays)
%                     .true_params    (optional override for ground-truth parameter vector)
%
% Output
%   spec : struct with fields:
%            .model          (from dream7_model1)
%            .Inc            (M x M incidence matrix)
%            .is_placeholder (true when using built-in topology)
%            .p_true         (ground-truth parameter vector)
%            .p_min, .p_max  (default parameter bounds)
%            .x0             (initial state vector, 2M x 1)
%            .tspan_full     (0:1:t_end)'
%            .noise_std_fn   (@(y) sqrt(0.01 + 0.04 * y.^2))
%            .noise_var_fn   (@(y) 0.01 + 0.04 * y.^2)
%            .observe_fn     (@(y_full, exp_def) noisy sampled observation matrix)
%            .experiments    (cell array of experiment definition structs with .name, .cost,
%                             .u, .obs_states, .t_idx, .assay_type, .pert_type, .target_gene)
%            .costs          (1 x N_exp vector of credit costs)

if nargin < 1 || isempty(Inc_or_preset)
  Inc_or_preset = 'benchmark_9gene';
end
if nargin < 2 || isempty(opts)
  opts = struct();
end

is_placeholder = false;
if ischar(Inc_or_preset)
  is_placeholder = true;
  switch lower(Inc_or_preset)
    case 'benchmark_9gene'
      % 9 genes, 13 directed regulatory links (7 activations, 6 inhibitions)
      % Total parameters = 9 gamma + 9 rho + 13 Kd + 13 h + 1 k = 45 (exact DREAM7 Model 1 count)
      % Note: placeholder topology (Synapse syn2821735 Additional file 1 not included in archive).
      Inc = zeros(9, 9);
      Inc(1, 2) =  1;  % p1 activates g2
      Inc(1, 3) =  1;  % p1 activates g3
      Inc(2, 3) = -1;  % p2 inhibits  g3
      Inc(2, 4) =  1;  % p2 activates g4
      Inc(3, 4) = -1;  % p3 inhibits  g4
      Inc(4, 5) =  1;  % p4 activates g5
      Inc(3, 6) =  1;  % p3 activates g6
      Inc(5, 6) = -1;  % p5 inhibits  g6
      Inc(6, 7) =  1;  % p6 activates g7
      Inc(4, 7) = -1;  % p4 inhibits  g7
      Inc(7, 8) =  1;  % p7 activates g8
      Inc(6, 8) = -1;  % p6 inhibits  g8
      Inc(8, 9) = -1;  % p8 inhibits  g9
    case 'compact_3gene'
      % 3-gene incoherent feed-forward loop (6 states, 3 edges, 13 parameters)
      Inc = [0  1  1;
             0  0 -1;
             0  0  0];
    otherwise
      error('dream7_experiments:UnknownPreset', 'Unknown preset: %s', Inc_or_preset);
  end
else
  Inc = Inc_or_preset;
end

model = dream7_model1(Inc);
M = model.M;

t_end = 20;
if isfield(opts, 't_end'), t_end = opts.t_end; end
tspan_full = (0:1:t_end)';

% DREAM7 exact heteroscedastic noise model:
%   v_noisy = max(0, v + 0.1 * g1 + 0.2 * g2 * v)
%   Var(v_noisy) = 0.01 + 0.04 * v^2
noise_var_fn = @(y) 0.01 + 0.04 * (max(y, 0).^2);
noise_std_fn = @(y) sqrt(noise_var_fn(y));

% Default ground-truth parameters (can be overridden via opts.true_params)
if isfield(opts, 'true_params') && ~isempty(opts.true_params)
  p_true = opts.true_params(:);
else
  p_true = zeros(model.n_params, 1);
  p_true(model.p_idx.gamma) = 1.2 + 0.35 * mod((0:(M - 1))' * 3, 5);
  if model.nI > 0
    p_true(model.p_idx.ki) = 0.8 + 0.3 * mod((0:(model.nI - 1))', 4);
    p_true(model.p_idx.ni) = 2.0 + 0.5 * mod((0:(model.nI - 1))', 3);
  end
  if model.nA > 0
    p_true(model.p_idx.ka) = 0.7 + 0.25 * mod((0:(model.nA - 1))', 4);
    p_true(model.p_idx.na) = 1.8 + 0.4 * mod((0:(model.nA - 1))', 3);
  end
  p_true(model.p_idx.rho) = 1.0 + 0.25 * mod((0:(M - 1))' * 2, 5);
  p_true(model.p_idx.k)   = 0.75;
end

% Generous positive parameter bounds
p_min = 0.1 * ones(model.n_params, 1);
p_max = 10.0 * ones(model.n_params, 1);
if model.nI > 0, p_min(model.p_idx.ni) = 0.5; p_max(model.p_idx.ni) = 5.0; end
if model.nA > 0, p_min(model.p_idx.na) = 0.5; p_max(model.p_idx.na) = 5.0; end
p_min(model.p_idx.k) = 0.1; p_max(model.p_idx.k) = 5.0;

x0 = 0.1 * ones(model.n_states, 1);

% DREAM7 credit costs (Meyer et al. 2014, PMC3927870)
cost_pert.wt  = 0;
cost_pert.ko  = 800;   % gene deletion: u.ko = 1 (thesis u_ko = 0)
cost_pert.kd  = 350;   % siRNA knockdown: 10x mRNA deg, u.kd = 9 (thesis u_kd = 10)
cost_pert.rbs = 450;   % RBS-down: 10x lower translation, u.oe = -0.9 (thesis u_rbs = 1/10)

cost_assay.fluor_2p    = 400;   % 2 proteins, every 1 time unit
cost_assay.micro_low   = 500;   % all mRNAs, every 4 time units
cost_assay.micro_high  = 1000;  % all mRNAs, every 2 time units

% Default protein pairs for fluorescence assays
if isfield(opts, 'protein_pairs') && ~isempty(opts.protein_pairs)
  pairs = opts.protein_pairs;
else
  if M == 3
    pairs = [1 2; 1 3; 2 3];
  else
    pairs = zeros(0, 2);
    for g = 1:2:(M - 1)
      pairs(end + 1, :) = [g, g + 1];
    end
    if mod(M, 2) == 1
      pairs(end + 1, :) = [M - 1, M];
    end
  end
end

t_idx_fluor = 1:numel(tspan_full);                         % every 1 time unit
t_idx_low   = find(mod(tspan_full, 4) == 0);               % every 4 time units
t_idx_high  = find(mod(tspan_full, 2) == 0);               % every 2 time units

experiments = {};

% Build perturbation catalog: WT + single-gene KO, KD, RBS-down
perts = struct('type', {}, 'gene', {}, 'cost', {}, 'u', {});
perts(end + 1) = struct('type', 'wt', 'gene', 0, 'cost', cost_pert.wt, 'u', model.default_u);
for g = 1:M
  u_ko = model.default_u; u_ko.ko(g) = 1.0;
  perts(end + 1) = struct('type', 'ko', 'gene', g, 'cost', cost_pert.ko, 'u', u_ko);

  u_kd = model.default_u; u_kd.kd(g) = 9.0;
  perts(end + 1) = struct('type', 'kd', 'gene', g, 'cost', cost_pert.kd, 'u', u_kd);

  u_rbs = model.default_u; u_rbs.oe(g) = -0.9;
  perts(end + 1) = struct('type', 'rbs', 'gene', g, 'cost', cost_pert.rbs, 'u', u_rbs);
end

for pi = 1:numel(perts)
  pt = perts(pi);
  if pt.gene == 0
    pt_label = 'WT';
  else
    pt_label = sprintf('%s_g%d', upper(pt.type), pt.gene);
  end

  % Microarray low-res (all mRNAs, every 4 time units)
  experiments{end + 1} = struct( ...
    'name', sprintf('%s_mRNA_low', pt_label), ...
    'cost', pt.cost + cost_assay.micro_low, ...
    'u', pt.u, ...
    'obs_states', 1:M, ...
    't_idx', t_idx_low, ...
    'assay_type', 'micro_low', ...
    'pert_type', pt.type, ...
    'target_gene', pt.gene);

  % Microarray high-res (all mRNAs, every 2 time units)
  experiments{end + 1} = struct( ...
    'name', sprintf('%s_mRNA_high', pt_label), ...
    'cost', pt.cost + cost_assay.micro_high, ...
    'u', pt.u, ...
    'obs_states', 1:M, ...
    't_idx', t_idx_high, ...
    'assay_type', 'micro_high', ...
    'pert_type', pt.type, ...
    'target_gene', pt.gene);

  % Fluorescence (2 proteins, every 1 time unit)
  for ri = 1:size(pairs, 1)
    p1 = pairs(ri, 1); p2 = pairs(ri, 2);
    experiments{end + 1} = struct( ...
      'name', sprintf('%s_fluor_p%dp%d', pt_label, p1, p2), ...
      'cost', pt.cost + cost_assay.fluor_2p, ...
      'u', pt.u, ...
      'obs_states', [M + p1, M + p2], ...
      't_idx', t_idx_fluor, ...
      'assay_type', 'fluor_2p', ...
      'pert_type', pt.type, ...
      'target_gene', pt.gene);
  end
end

costs = cellfun(@(e) e.cost, experiments);

spec = struct();
spec.model          = model;
spec.Inc            = Inc;
spec.is_placeholder = is_placeholder;
spec.p_true         = p_true;
spec.p_min          = p_min;
spec.p_max          = p_max;
spec.x0             = x0;
spec.tspan_full     = tspan_full;
spec.noise_std_fn   = noise_std_fn;
spec.noise_var_fn   = noise_var_fn;
spec.observe_fn     = @apply_observation;
spec.experiments    = experiments;
spec.costs          = costs;

end

function y_obs = apply_observation(y_traj_full, exp_def, add_noise)
% y_traj_full: T_full x (2M) matrix from simulate_ode
if nargin < 3, add_noise = true; end
y_sub = y_traj_full(exp_def.t_idx, exp_def.obs_states)';  % n_obs x T_obs
if add_noise
  g1 = randn(size(y_sub));
  g2 = randn(size(y_sub));
  y_obs = max(0, y_sub + 0.1 * g1 + 0.2 * g2 .* y_sub);
else
  y_obs = y_sub;
end
end
