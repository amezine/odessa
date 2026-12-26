function varargout = simulate( obj, varargin )

if nargin > 1
    argone = varargin{1};
else
    [varargout{1:nargout}] = simulate([obj.model],varargin{:});
    return;
end

if iscellstr(argone)
    for i = 1:numel(nargone)
        [varargout{1:nargout}] = simulate(find(obj.model,argone{i}),varargin{2:end});
    end
elseif ischar(argone)
    [varargout{1:nargout}] = simulate(find(obj.model,argone),varargin{2:end});
elseif isa(argone,'Model')
    [varargout{1:nargout}] = simulate(argone,varargin{2:end});
else
    [varargout{1:nargout}] = simulate(obj.model,varargin{:});
end

end
