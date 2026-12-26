function [M,P,D] = ukf_predict1(M,P,f,Q,varargin)
% UKF_PREDICT1 Nonaugmented (Additive) UKF prediction step
%
% Syntax
%   [M,P] = ukf_predict1(M,P,f,Q,f_param,alpha,beta,kappa)
%
% Description
%   [M,P] = ukf_predict1(M,P,f,Q,f_param,alpha,beta,kappa) performs
%   additive form Unscented Kalman Filter prediction step.
%
%   Function a should be such that it can be given
%   DxN matrix of N sigma Dx1 points and it returns
%   the corresponding predictions for each sigma
%   point.
%
% Input
%   M | N x 1 double    | Mean state estimate of previous step
%   P | N x N double    | State covariance of previous step
%   f | function handle | Dynamic model function as a matrix A defining linear function a(x) = A*x, inline function, function handle or name of function in form a(x,param)
%
% Option
%   Q       | double | Process noise of discrete model      (default 0  )
%   f_param | double | Parameters of f                      (default [] )
%   alpha   | double | Transformation parameter             (default 0.5)
%   beta    | double | Transformation parameter             (default 2  )
%   kappa   | double | Transformation parameter             (default 3-n)
%
% Out
%   M   | double | Updated state mean
%   P   | double | Updated state covariance
%
%
% See also
%   ukf_update1 | ukf_predict2 | ukf_update2 | ukf_predict3 | ukf_update3
%   ut_transform | ut_weights | ut_mweights | ut_sigmas

if nargin == 0 ;  help(mfilename) ; return ; end

% Check which arguments are there
if nargin < 4
    Q = [];
    if nargin < 3
        f = [];
    end
end

% Apply defaults
if isempty(f)
    f = eye(size(M,1));
end
if isempty(Q)
    Q = zeros(size(M,1));
end

% Do transform and add process noise
[M,P,D] = ut_transform(M,P,f,varargin{:});
P = P + Q;

end

% Copyright (C) 2003-2006 Simo S�rkk�
%
% $Id: ukf_predict1.m 483 2010-10-18 08:54:19Z jmjharti $
%
% This software is distributed under the GNU General Public
% Licence (version 2 or later); please refer to the file
% Licence.txt, included with the software, for details.
