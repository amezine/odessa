function varargout = states(varargin)
% STATES Shortcut for constructing Specie objects
%   Constructed objects are written the workspace.
%
% Syntax
%   states state1 state2 ... staten
%   [s{1:N}] = states('state1', 'state2',...,'stateN')
%   s = states('state1', 'state2',...,'staten')
%
% See Also
%   State | Specie | species | Gene | genes | MRna | mrnas | Protein | proteins

switch nargout
    case 0
        for i = 1:nargin
            assignin('caller',varargin{i},State(varargin{i}));
        end
    case nargin
        varargout = cell(State(varargin));
    case 1
        varargout{1} = State(varargin);
    otherwise
        error('Number of output arguments must be 0, 1 or nargin')
end

end
