function [ random ] = mvnrnd(normal, N)
% Normal.mvnrnd Generate iid multivariates Gaussian data with mu mean and sigma covariance
%
% Syntax
%   [ random ] = mvnrnd(normal, nb_points)
%
% Input Arguments
%   normal    | Normal       | Normal Distribution object
%   N         | double       | (positive integer) number of points to generate
%
% Output Arguments
%   random    | N x p double | random points generated
%
% See Also
%   Normal

if nargin == 1 ; N = 1; end

MU    = normal.mean;
SIGMA = normal.covariance;

P = size(MU,2);

% Generate N x p centered reduced Gaussian var
% with Box-Muller transform

u1 = rand(N,P);
u2 = rand(N,P);

std_red_gaussian = sqrt(-2*log(u1)).*cos(2*pi*u2);

% Affine transformation gives us data distributed along N(mu,sigma)
A = chol(SIGMA);

random = ones(N,1)*MU + std_red_gaussian * A;

end

% Author    : A.Fouchet
% Co-author : A.Mezine
% Version   : 20 March 2013
%
% This code is part of the ODESSA project - ANR-09-SYSC-009
%
% This software is distributed under the GNU General Public
% Licence (version 3 or later); please refer to the file
% Licence.txt, included with the software, for details.
