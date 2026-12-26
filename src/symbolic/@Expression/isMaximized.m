% isMaximized Return true is a maximal value is affected to a Parameter object
%
% Syntax
%   output = quantity.isMaximized()
%
% Input Argument
%   quantity | Quantity | Quantity object
%
% Output Argument
%      output | logical  | True if a minimal value is affected
%
% See Also
%   maximize, minimize, isMinimised


function boolean = isMaximized(quantity)

boolean = not(cellfun('isempty',{quantity.max}));

end
