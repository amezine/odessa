function varargout = proteins(varargin)
% PROTEINS Shortcut for constructing a set Protein objects in the Workspace
%
% Syntax
%   proteins protein1 protein2 ... proteinN
%
% See Also
%   Protein | genes | species | mrnas

switch nargout
    case 0
        for i = 1:nargin
            assignin('caller',varargin{i},Protein(varargin{i}));
        end
    case nargin
        varargout = cell(Protein(varargin));
    case 1
        varargout{1} = Protein(varargin);
    otherwise
        error('Number of output argument must be 0, 1 or nargin')
end

end
