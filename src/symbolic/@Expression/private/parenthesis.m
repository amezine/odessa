function str = parenthesis(obj,varargin)

if numel(obj) == 1
    if isa(obj,'Expression') && any(strcmp(obj.lastop,varargin))
        str = '(%s)';
    else
        str = '%s';
    end    
else
    if all(isa(obj(:),'Expression')) && any(ismember({obj.lastop},varargin))
        str = '(%s)';
    else
        str = '%s';
    end
end

end
