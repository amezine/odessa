% ut_weights Generate unscented transformation weights
%
% Syntax:
%   [WM,WC,c] = ut_weights(n,alpha,beta,kappa)
%
% Input
%   n     | integer | Dimensionality of random variable
%   alpha | double  | Transformation parameter  (optional, default 0.5)
%   beta  | double  | Transformation parameter  (optional, default 2  )
%   kappa | double  | Transformation parameter  (optional, default 3-n)
%
% Output
%   WM | 2*N+1 double | Weights for mean calculation
%   WC | 2*N+1 double | Weights for covariance calculation
%   c  | double       | Scaling constant
%
% Description
%   Computes unscented transformation weights.
%
% See also
%   ut_mweights, ut_transform, ut_sigmas


% Copyright (C) 2006 Simo S�rkk�
%
% $Id: ut_weights.m 467 2010-10-12 09:30:14Z jmjharti $
%
% This software is distributed under the GNU General Public
% Licence (version 2 or later); please refer to the file
% Licence.txt, included with the software, for details.

function [WM,WC,c] = ut_weights(L,alpha,beta,kappa)

if nargin < 2
  alpha = 0.5;
end
if nargin < 3
  beta = 2;
end
if nargin < 4 || isempty(kappa)
  kappa = 3 - L;
end

% Compute the normal weights
lambda = alpha^2 * (L + kappa) - L;

WM(2:2*L+1,1) = 1 / (2 * (L + lambda));
WC(2:2*L+1,1) = WM(2:end);

WM(1) = lambda / (L + lambda);
WC(1) = lambda / (L + lambda) + (1-alpha^2 + beta);

c = L + lambda;


end
