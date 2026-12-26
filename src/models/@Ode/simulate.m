function varargout = simulate(obj,varargin)
% SIMULATE Simulate the model and return the output
%
% Syntax
%   [time, y] = ode.SIMULATE(time, init, param, input)
%   [ts] = ode.SIMULATE(...)
%   ode.SIMULATE(...)
%
% Description
%   [time, y] = ode.SIMULATE(time, init, param, input) solve
%   the ode and return time and the corresponding output
%
%   [ts] = ode.SIMULATE(...) return the result in Timeseries
%   object
%
%   ode.SIMULATE(...) plot the result and save the result in
%   ode.data.simulation
%
% Input Arguments
%   ode   | Ode    | Ordinary Differential Equation object
%   time  | double | Real vector of simulated points
%   init  | double | Initial State Value
%   param | double | Parameter Value
%   input | double | Input value

obj.update;

[varargin{1:4}] = argchk(varargin,...
    '-time'     , [],...
    '-state'    , [],...
    '-parameter', [],...
    '-input'    , []);

[varargout{1:nargout}] = simulate_(obj,varargin{:});

end
