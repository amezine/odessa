% maximize Set min properties to a Quantity object
%
% Syntax
%   parameter.maximize(value)
%
% Input Argument
%   quantity | Quantity  | Quantity object that must be maximized
%   value    | double    | numerical value maximized to the parameter
%
% Example
%   % Create of Quantity object
%   Q = Quantity('q');
%
%   % Assign a value to the maximum of Q
%   Q.maximize(0);
%
% See Also
%   minimize


function maximize(quantity,max)
set(quantity,'max',max)
end
