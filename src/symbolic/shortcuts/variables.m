function varargout = variables( varargin )
% VARIABLES Shortcut for constructing several Variable objects.
%    objects are written in the caller
%
% Syntax
%   variables var1 var2 ... varn
%
% See Also 
%   Variable


switch nargout
    case 0
        for i = 1:nargin
            assignin('caller',varargin{i},Variable(varargin{i}));
        end
    case nargin
        varargout = cell(Variable(varargin));
    case 1
        varargout{1} = Variable(varargin);
    otherwise
        error('Number of output argument must be 0, 1 or nargin')
end

end
