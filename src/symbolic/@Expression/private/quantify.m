function varargout = quantify(format,varargin)

if nargout == 0
    obj = varargin{1};
    argNames = cellfun(@num2cellstr,varargin,'UniformOutput',false);
    Argin = varargin;
    dim = [cellfun('size',Argin,1);cellfun('size',Argin,2)];
    if  dim(:,1) == dim(:,end)
        Argin = arrayfun(@(varargin) varargin,Argin{:},'UniformOutput',false);
        formula = cellfun(@(varargin) sprintf(format,varargin{:}),argNames{:},'UniformOutput',false);
    elseif numel(Argin{2}) == 1
        Argin = arrayfun(@(varargin) [varargin Argin{2}],Argin{1},'UniformOutput',false);
        formula = cellfun(@(varargin) sprintf(format,varargin{:},argNames{2}{1}),argNames{1},'UniformOutput',false);
    else
        Argin = arrayfun(@(varargin) [Argin{1} varargin],Argin{2},'UniformOutput',false);
        formula = cellfun(@(varargin) sprintf(format,argNames{1}{1},varargin{:}),argNames{2},'UniformOutput',false);
    end
    if isa(obj,'Function')
        obj.set('formula',formula,'format_',format,'argin',Argin);        
    end
    varargout = formula;
else
    varargout{1} = Function(format,varargin{:});
end

end
