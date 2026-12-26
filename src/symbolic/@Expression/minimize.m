% minimize gives a value to a Quantity object
%
% Syntax
%   quantity.minimize(value)
%
% Input Argument
%   quantity | Quantity  | Quantity object that must be minimized
%   value    | double    | Minimal value of the quantity
%
% Example
%   % Create of Quantity object
%   Q = Quantity('q');
%
%   % Assign a value to the minimum of Q
%   Q.minimize(0);
%
% See Also
%   Quantity/maximize, Quantity/set


function minimize(quantity, min)
set(quantity,'min',min);
end
