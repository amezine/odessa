function varargout = inputs( varargin )
% INPUTS Shortcut for constructing Variable objects in the workspace
%
% Syntax
%   inputs input1 input2 ... inputn
%
% See Also
%   Input | Variable | Parameter | parameters

switch nargout
    case 0
        for i = 1:nargin
            assignin('caller',varargin{i},Input(varargin{i}));
        end
    case nargin
        varargout = cell(Input(varargin));
    case 1
        varargout{1} = Input(varargin);
    otherwise
        error('Number of output argument must be 0, 1 or nargin')
end

end
