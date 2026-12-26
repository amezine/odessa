function addReaction(obj,varargin)
% ADDREACTION Add a new reaction to Specie Object
%
% Syntax
%   specie.addReaction(rate)
%
% Input
%   specie | Specie   | Chemical Specie object
%   rate   | Function | Expression of the reaction rate
%
% Output
%    None
%
% Example
%   % Declaration of kinetic parameters and chemical species
%   parameters gamma k;
%   species x;
%
%   % Add synthesis reaction
%   x.addReaction(gamma);
%
%   % Add degradation reaction
%   x.addReaction(k*x);
%
%   % Display rate equation associated to the specie x
%   x.equation.name
%
% See also
%   removeReaction

if nargin == 1; help('Specie.addReaction'); return; end

k = find(cellfun('isclass',varargin,'Reaction'));

if isempty(k)
    r = Reaction(varargin{:});
else
    r = vertcat(varargin{k});
    varargin(k) = [];
    if numel(varargin) > 0
        r = [r;Reaction(varargin{:})];
    end
end

for i = 1:numel(obj)
    obj(i).reaction = [obj(i).reaction;r(i)];
end

end
