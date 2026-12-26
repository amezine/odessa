function model = dream7_model1(Incidence)
% DREAM7_MODEL1 Build a fast plain-struct ODE model matching dream6_constructor2.m.
%
% Syntax
%   model = dream7_model1(Incidence)
%
% Description
%   Precomputes edge indices from the M x M incidence matrix so the ODE
%   right-hand side can be evaluated quickly by lsode, ode15s, or ode45.
%
%   Convention (matches src/biology/networks/dream6_constructor2.m):
%     Incidence(i, j) > 0   : protein i activates mRNA j
%     Incidence(i, j) < 0   : protein i inhibits mRNA j
%     isnan(Incidence(i,j)) : both activation and inhibition
%
%   State vector x (2*M x 1):
%     x(1:M)       = mRNA concentrations r_1..r_M
%     x(M+1:2*M)   = protein concentrations p_1..p_M
%
%   Parameter vector p:
%     [gamma (M); ki (nI); ni (nI); ka (nA); na (nA); rho (M); k (1)]
%   where [iI, jI] = find(I) and [iA, jA] = find(A) (column-major).
%
%   Perturbation input struct u (all optional, default zeros = unperturbed):
%     u.ko (M x 1): knock-out       (thesis u_ko = 0   <-> ko = 1)
%     u.kd (M x 1): knock-down      (thesis u_kd = 10  <-> kd = 9)
%     u.oe (M x 1): RBS / overexpr. (thesis u_rbs = .1 <-> oe = -0.9)

[M, N] = size(Incidence);
assert(M == N, 'dream7_model1:SquareMatrix', 'Incidence matrix must be square.');

A = (Incidence > 0) | isnan(Incidence);
I = (Incidence < 0) | isnan(Incidence);

[iA, jA] = find(A);
[iI, jI] = find(I);
nA = numel(iA);
nI = numel(iI);

has_act = false(M, 1);
has_act(jA) = true;

% Parameter slices
idx = 0;
p_idx.gamma = (idx + 1):(idx + M);   idx = idx + M;
p_idx.ki    = (idx + 1):(idx + nI);  idx = idx + nI;
p_idx.ni    = (idx + 1):(idx + nI);  idx = idx + nI;
p_idx.ka    = (idx + 1):(idx + nA);  idx = idx + nA;
p_idx.na    = (idx + 1):(idx + nA);  idx = idx + nA;
p_idx.rho   = (idx + 1):(idx + M);   idx = idx + M;
p_idx.k     = idx + 1;               idx = idx + 1;

names = cell(idx, 1);
c = 0;
for i = 1:M,  c = c + 1; names{c} = sprintf('gamma%d', i); end
for e = 1:nI, c = c + 1; names{c} = sprintf('ki_%d_%d', iI(e), jI(e)); end
for e = 1:nI, c = c + 1; names{c} = sprintf('ni_%d_%d', iI(e), jI(e)); end
for e = 1:nA, c = c + 1; names{c} = sprintf('ka_%d_%d', iA(e), jA(e)); end
for e = 1:nA, c = c + 1; names{c} = sprintf('na_%d_%d', iA(e), jA(e)); end
for i = 1:M,  c = c + 1; names{c} = sprintf('rho%d', i); end
names{end} = 'k';

model = struct();
model.M = M;
model.nA = nA;
model.nI = nI;
model.iA = iA;
model.jA = jA;
model.iI = iI;
model.jI = jI;
model.has_act = has_act;
model.no_act_idx = find(~has_act);
model.p_idx = p_idx;
model.n_states = 2 * M;
model.n_params = idx;
model.param_names = names;
model.default_u = struct('ko', zeros(M, 1), 'kd', zeros(M, 1), 'oe', zeros(M, 1));
model.rhs = @(t, x, params, u) eval_rhs(t, x, params, u, model);

end

function dx = eval_rhs(~, x, params, u, model)
M = model.M;
r = x(1:M);
p = max(x(M+1:2*M), 0); % keep Hill powers real if solver probes slightly < 0

pi_idx = model.p_idx;
gamma = params(pi_idx.gamma);
rho   = params(pi_idx.rho);
k     = params(pi_idx.k);

act = zeros(M, 1);
act(model.no_act_idx) = 1;
if model.nA > 0
  ka = params(pi_idx.ka);
  na = params(pi_idx.na);
  for e = 1:model.nA
    pe_n = p(model.iA(e)) ^ na(e);
    ke_n = ka(e) ^ na(e);
    act(model.jA(e)) = act(model.jA(e)) + pe_n / (ke_n + pe_n);
  end
end

inh = ones(M, 1);
if model.nI > 0
  ki = params(pi_idx.ki);
  ni = params(pi_idx.ni);
  for e = 1:model.nI
    pe_n = p(model.iI(e)) ^ ni(e);
    ke_n = ki(e) ^ ni(e);
    inh(model.jI(e)) = inh(model.jI(e)) * (ke_n / (ke_n + pe_n));
  end
end

if isempty(u)
  dr = gamma .* act .* inh - r;
  dp = rho .* r - k * p;
else
  one_minus_ko = 1 - u.ko;
  dr = one_minus_ko .* gamma .* act .* inh - (1 + u.kd) .* r;
  dp = (1 + u.oe) .* one_minus_ko .* rho .* r - k * p;
end

dx = [dr; dp];
end
