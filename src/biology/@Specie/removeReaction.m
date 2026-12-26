function removeReaction(specie,name)
% REMOVEREACTION remove the reaction that is called name
%
% Syntax
%   specie.removeReaction(name)
%
% Input
%   specie | Specie   | Object that need add of a new reaction
%   name   | char     | Name given to the reaction
%
% Output
%    None
%
% Example
%	% Declaration of kinetic parameters and chemical species
%   parameters basal gamma k;
%   species x y;
% 
%   % Add synthesis reactions
%   x.addReaction('synthesis1',basal);
%   x.addReaction('synthesis2',gamma * y);
%   
%   % Add degradation reaction
%   x.addReaction('degradation',k*x);
% 
%   % Display rate equation associated to the specie x
%   x.equation.name
%
%   % Remove a reaction
%   x.removeReaction('synthesis1')
%
%   % Remove all reaction
%   x.removeReaction();
%
% See also 
%   addReaction

r = specie.reactions;
if nargin == 1
    r = Reaction;
else
    r(r == r.find(name)) = [];
end
save = specie.reactions;
specie.reactions = r;

try
    specie.update();
catch ME
    specie.reactions = save;
    error(ME.message)
end

end
