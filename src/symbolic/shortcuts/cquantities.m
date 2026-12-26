function varargout = cquantities( varargin )
% CQUANTITIES Shortcut for constructing several CQuantity objects.
%   Output is produce in caller workspace
%
% Syntax
%   cquantities par1 par2 ... parn
%
% See Also 
%   CQuantity

switch nargout
    case 0
        for i = 1:nargin
            assignin('caller',varargin{i},CQuantity(varargin{i}));
        end
    case nargin
        varargout = cell(CQuantity(varargin));
    case 1
        varargout{1} = CQuantity(varargin);
    otherwise
        error('Number of output argument must be 0, 1 or nargin')
end

end
