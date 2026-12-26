function varargout = parameters( varargin )
% PARAMETERS Shortcut for constructing several Parameter objects. objects are written in the workspace
%
% Syntax
%   parameters par1 par2 ... parn
%
% See Also
%   Parameter

switch nargout
    case 0
        for i = 1:nargin
            assignin('caller',varargin{i},Parameter(varargin{i}));
        end
    case nargin
        varargout = cell(Parameter(varargin));
    case 1
        varargout{1} = Parameter(varargin);
    otherwise
        error('Number of output argument must be 0, 1 or nargin')
end

end
