% ISASSIGNED return true is a value is affected to a Parameter object
%
% Synthax :
%   output = input.isAssigned()
%
% Input :
%   input : Input : Input object for which you want determine
%                           if it is assigned
%
% Output :
%      output : logical   : boolean that say if the Input object has
%                           his value assigned
%
% See Also
%   assign, unassign, view
% -------------------------------------------------------------------------

function output = isAssigned(input)

output = not(cellfun('isempty',{input.value}));

end
