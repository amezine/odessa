function varargout = convert(quantity,unit)
% CONVERT Modify unit attributes of Quantity object
%
% Syntax
%   quantity.convert('unit')
%
% Input Argument
%   quantity | Quantity | Quantity object
%   unit     | char     | New unit of the Quantity object
%
% See also
%   Entity/set

[varargout{1:nargout}] = set(quantity,'unit',unit)

end
