function [varargout] = learn(obj,varargin)
% LEARN Estimate the parameter of the Ode
%
% Syntax
%   [MM,PP,covStates] = learn(model,data)
%   [MM,PP,covStates] = learn(model,data,M,P,SIGMA,learner,maxIter,treshold,mode)
%
% Input Arguments
%   data    | TimeSeries      | timeseries of observation
%           | NxT - double    | matrix of observation
%
% Optional Arguments
%   M        | P   - double     | mean of prior parameter
%   P        | PxP - double     | covariance of prior parameter
%   SIGMA    | NxN - double     | covariance matrix of the gaussian noise associated to the observed data
%   learner  | function_handle  | method used to estimate the model
%   maxIter  | double           | number of iterations
%   treshold | double           | treshold apply to the sum of the covariance matrix to stop the iteration
%   mode     | 'batch'/'online' | determine how data are combined
%
% Output
%   MM | double | mean of the posterior distribution on parameters
%   PP | double | covariance of the posterior distribution on parameters
%
% See Also
%   Ode.simulate

if nargin == 1 ; help Ode.learn; return ; end

obj.update;

[varargout{1:nargout}] = obj.learner.run(obj, varargin{:});

end
