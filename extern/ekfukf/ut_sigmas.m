function X = ut_sigmas(M,P,c)
% UT_SIGMAS Generate Sigma Points for Unscented Transformation
%
% Syntax
%   X = ut_sigmas(M,P,c)
%
% Description:
%   X = ut_sigmas(M,P,c) Generates sigma points and associated weights for Gaussian
%   initial distribution N(M,P). For default values of parameters
%   alpha, beta and kappa see UT_WEIGHTS.
%
% Input
%   M | double | Initial state mean (Nx1 column vector)
%   P | double | Initial state covariance
%   c | double | Parameter returned by UT_WEIGHTS
%
% Output
%   X || Matrix where 2N+1 sigma points are as columns
%
% See also
%   ut_weights | ut_transform | ut_sigmas

for i = 1:size(M,3)
    A = schol(P(:,:,i));
    X(:,:,i) = [zeros(size(M,1),size(M,2)) A -A];
    X(:,:,i) = bsxfun(@plus,sqrt(c)*X(:,:,i),M(:,:,i));
end

end

% Copyright (C) 2006 Simo Särkkä
%
% $Id: ut_sigmas.m 109 2007-09-04 08:32:58Z jmjharti $
%
% This software is distributed under the GNU General Public
% Licence (version 2 or later); please refer to the file
% Licence.txt, included with the software, for details.
