function [ new ] = insert( old, e, k )
% INSERT Insert an element in an array at a specific position
%
% Syntax
%   new = insert( old, element, position )

if nargin == 0 ; help insert ; return ; end

N = numel(old);

if size(old,2) == 1
    new(setdiff(1:N+numel(k),k),1) = old;
    new(k,1) = e;
elseif size(old,1) == 1
    new(1,setdiff(1:N+numel(k),k)) = old;
    new(1,k) = e;
else
    new(1,setdiff(1:N+numel(k),k)) = old;
    new(1,k) = e;    
end

end
