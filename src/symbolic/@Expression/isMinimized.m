% isMinimized Return true is a minimal value is affected to a Quantity 
%   object
%
% Syntax
%   output = quantity.isMinimized()
%
% Input
%   quantity | Quantity | Quantity object
%
% Output
%      output | logical  | True if a minimal value is affected
%
% See Also
%   Quantity/minimize, Quantity/maximize, Quantity/isMaximised


function boolean = isMinimized(quantity)

boolean = not(cellfun('isempty',{quantity.min}));

end
