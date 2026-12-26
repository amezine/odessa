function [L,def] = schol(A)
% SCHOL	Cholesky factorization for positive semidefinite matrices
%
% Syntax
%   [L,def] = schol(A)
%
% Input Argument
%   A | double | Symmetric posisitif semi definitie matrix to be factorized
%
% Output Argument
%   L   | double  | Lower triangular matrix such that A=L*L' if def>=0.
%   def |{ 1,0,-1}| Value denoting that A was positive definite, positive semidefinite or negative definite, respectively.
%
% Description
%   Compute lower triangular Cholesky factor L of symmetric positive
%   semidefinite matrix A such that
%
%   A = L*L'
%
% See also
%   chol

if nargin == 0 ; help schol ; return ; end

L  = zeros(size(A));
def = 1;
for i = 1:size(A,1)
    for j = 1:i
        s = A(i,j) - sum(L(i,1:j-1).*L(j,1:j-1));
        if j < i
            if L(j,j) > eps
                L(i,j) = s / L(j,j);
            else
                L(i,j) = 0;
            end
        else
            if (s < -eps)
                s = 0;
                def = -1;
            elseif (s < eps)
                s = 0;
                def = min(0,def);
            end
            L(j,j) = sqrt(s);
        end
    end
end

end

% Copyright (C) 2006 Simo Särkkä
%
% $Id: schol.m 111 2007-09-04 12:09:23Z ssarkka $
%
% This software is distributed under the GNU General Public
% Licence (version 2 or later); please refer to the file
% Licence.txt, included with the software, for details.
