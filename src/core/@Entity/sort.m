function [obj,IX,names] = sort(obj)
% SORT Sort objects alphabetically according to the their names
%
% Syntax
%   B = SORT(A)
%   [B,IX] = SORT(A)
%
% Input
%   A | Entity | Entity object
%
% Output
%   B  | Entity  | Sorted entity object
%   IX | double  | Index of sorted 
%
% Example
%   parameters a b c
%   view([c;b;a])
%   view(sort([c;b;a]))
%
% See Also 
%   sort, Entity/sortNat

[names,IX] = sort({obj.name});
obj = obj(IX);

end
