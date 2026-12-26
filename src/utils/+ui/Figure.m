function varargout = Figure( names, varargin )

if nargin == 0
    varargout = builtin('figure');return;
end
if iscell(names)
    [varargout{1:nargout}] = cellfun(@(name) figure('NumberTitle','off','name',name, varargin{:}),names);
else
    [varargout{1:nargout}] = figure('NumberTitle','off','name',names, varargin{:} );
end

end
