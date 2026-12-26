function varargout = quantify(operation,varargin)

if nargout == 0
    argnames = cellfun(@num2str,varargin(2:end),'uniformoutput',false);
    varargin{2}.formula_ = sprintf(varargin{1},argnames{:});
    
    varargin(cellfun(@isnumeric,varargin)) = [];
    varargin{2}.arguments_ = cellfun(@(x) getArguments(x),varargin(2:end),'UniformOutput',false);
    varargin{2}.lastOperation = operation;
else
    varargout{1} = Function(varargin{:});
    varargout{1}.lastOperation = operation;
end

end
