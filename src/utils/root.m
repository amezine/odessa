function varargout = root(varargin)
% ROOT Give folder where a file is located
%
% Syntax
%   path = root(filename)
%
% Input Arguments
%   filename | class | name
%
% Output Arguments
%   path | char | path to the specified file
%
% See Also
%   goto, ppd, pwd

if nargin == 0
    [varargout{1:nargout}] = ppd;
elseif isdir(varargin{1})
    varargout{1} = fileparts(varargin{1});
else
    varargout{1} = fileparts(which(varargin{1}));
end

end
