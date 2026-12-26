function [t_out, y_out] = simulate_ode(rhs, tspan, x0, solver, opts)
% SIMULATE_ODE Integrate dx/dt = rhs(t, x) with an Octave ODE solver.
%
% Syntax
%   [t_out, y_out] = simulate_ode(rhs, tspan, x0, solver, opts)
%
% Inputs
%   rhs    : function handle @(t, x) returning column vector dx/dt
%   tspan  : vector of output times (length >= 2, strictly increasing)
%   x0     : column vector of initial states
%   solver : 'lsode' (default, compiled ODEPACK),
%            'ode15s' (compiled SUNDIALS IDA),
%            'ode45' (pure m-file Dormand-Prince),
%            'ode23' (pure m-file Bogacki-Shampine)
%   opts   : optional struct with fields reltol (default 1e-6), abstol (default 1e-8)
%
% Outputs
%   t_out  : column vector of times (length T)
%   y_out  : T x n_states matrix of state trajectories

if nargin < 4 || isempty(solver)
  solver = 'lsode';
end
if nargin < 5 || isempty(opts)
  opts = struct();
end

reltol = 1e-6;
abstol = 1e-8;
if isfield(opts, 'reltol'), reltol = opts.reltol; end
if isfield(opts, 'abstol'), abstol = opts.abstol; end

tspan = tspan(:);
x0 = x0(:);

persistent last_reltol last_abstol last_method;

switch lower(solver)
  case 'lsode'
    if isfield(opts, 'method')
      method = opts.method;
    else
      method = 'adams';
    end
    if isempty(last_reltol) || last_reltol ~= reltol
      lsode_options('relative tolerance', reltol);
      last_reltol = reltol;
    end
    if isempty(last_abstol) || last_abstol ~= abstol
      lsode_options('absolute tolerance', abstol);
      last_abstol = abstol;
    end
    if isempty(last_method) || ~strcmp(last_method, method)
      lsode_options('integration method', method);
      last_method = method;
    end
    y_out = lsode(@(x, t) rhs(t, x), x0, tspan);
    t_out = tspan;

  case 'ode15s'
    ode_opts = odeset('RelTol', reltol, 'AbsTol', abstol);
    [t_out, y_out] = ode15s(rhs, tspan, x0, ode_opts);

  case 'ode45'
    ode_opts = odeset('RelTol', reltol, 'AbsTol', abstol);
    [t_out, y_out] = ode45(rhs, tspan, x0, ode_opts);

  case 'ode23'
    ode_opts = odeset('RelTol', reltol, 'AbsTol', abstol);
    [t_out, y_out] = ode23(rhs, tspan, x0, ode_opts);

  otherwise
    error('simulate_ode:UnknownSolver', 'Unknown solver: %s', solver);
end

end
