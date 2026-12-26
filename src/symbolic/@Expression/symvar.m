function var = symvar(quantity)
% SYMVAR Determine symbolic variables in expression
%
% Syntax
%   var = symvar(quantity);
%
% Input Argument
%   quantity | Quantity | Quantity object
%
% Output Argument
%        var | cellstr  | List of detected variable
%
% See Also
%   symvar

var = symvar(quantity.formula);

end
