% UT_TRANSFORM
%   Perform unscented transform
%
% Syntax
%   [mu,S,C,X,Y,w] = UT_TRANSFORM(M,P,g,g_param,tr_param)
%
% Input
%   M || Random variable mean (Nx1 column vector)
%   P || Random variable covariance (NxN pos.def. matrix)
%   g || Transformation function of the form g(x,param) as matrix, inline function, function name or function reference
%
% Option
%   g_param || Parameters of g               (optional, default empty)
%   tr_param || Parameters of the transformation as:
%       alpha = tr_param{1} || Transformation parameter      (optional)
%       beta  = tr_param{2} || Transformation parameter      (optional)
%       kappa = tr_param{3} || Transformation parameter      (optional)
%       mat   = tr_param{4} || If 1 uses matrix form         (optional, default 0)
%       X     = tr_param{5} || Sigma points of x
%       w     = tr_param{6} || Weights as cell array {mean-weights,cov-weights,c}
%
% Output
%   mu || Estimated mean of y
%    S || Estimated covariance of y
%    C || Estimated cross-covariance of x and y
%    X || Sigma points of x
%    Y || Sigma points of y
%    w || Weights as cell array {mean-weights,cov-weights,c}
%
% Description
%   For default values of parameters, see <a href="matlab:doc ut_weights">ut_weights</a>
%
% See also
%   ut_weights | ut_mweights | ut_sigmas

% Copyright (C) 2006 Simo Särkkä
%               2010 Jouni Hartikainen
%
% $Id: ut_transform.m 482 2010-10-18 07:53:23Z jmjharti $
%
% This software is distributed under the GNU General Public
% Licence (version 2 or later); please refer to the file
% Licence.txt, included with the software, for details.

function [mu,S,C,X,Y,w] = ut_transform(M,P,g,g_param,varargin)


if nargin < 4
    g_param = [];
end

[WM,W,c] = ut_mweights(size(M,1), varargin{:});
X = ut_sigmas(M,P,c);
w = {WM,W,c};

% Propagate through the function

if isnumeric(g)
    Y = g*X;
elseif isempty(g_param)
    Y = feval(g,X);
else
    Y = feval(g,X,g_param);
end

mu = Y*WM;
S  = Y*W*Y';
if size(X,3) == 1
    C = X*W*Y';
else
    C = [];
    for k = 1:size(X,3)
        C = [C;X(:,:,k)*W*Y'];
    end
end

end
