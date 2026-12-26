function ignore(quantity)
% IGNORE Delete all listener of an object
%
% Syntax
%   quantity.IGNORE();
%
% Input
%   quantity| Quantity | Quantity object
%
% See Also
%   listen
delete(quantity.listened);
end
