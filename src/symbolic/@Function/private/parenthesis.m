function str = parenthesis(q,varargin)
if isprop(q,'lastop_') && any(strcmp(q.lastop_,varargin))
    str = '(%s)';
else
    str = '%s';
end
end
