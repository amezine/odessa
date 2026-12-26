function varargout = plot(array,varargin)

array = array(1).objects;

if nargout > 0    
    varargout = cell(numel(array));
    for i = 1:numel(array)
        varargout{i} = plot(array{i},varargin{:});
    end
else
    for i = 1:numel(array)
        plot(array{i},varargin{:});
    end
end

end
