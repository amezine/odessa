function varargout = quantify(operation,format,varargin)

if nargout == 0
    argnames = cellfun(@num2str,varargin,'uniformoutput',false);
    varargin{1}.formula_ = sprintf(format,argnames{:});
    
    varargin(cellfun(@isnumeric,varargin)) = [];
    varargin{1}.argin_ = cellfun(@(x) getArgin(x),varargin,'UniformOutput',false);
    varargin{1}.lastop_ = operation;
else
    varargout{1} = Function(format,varargin{:});
    varargout{1}.lastop_ = operation;
end

end
