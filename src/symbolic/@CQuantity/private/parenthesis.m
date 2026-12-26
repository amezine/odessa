function str = parenthesis(q,varargin)
if isa(q,'Expression') && any(strcmp(q.lastop_,varargin))
    str = '(%s)';
else
    str = '%s';
end
end
