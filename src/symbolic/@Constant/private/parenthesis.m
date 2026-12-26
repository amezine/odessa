function str = parenthesis(q,varargin)
if isprop(q,'lastOperation') && any(strcmp(q.lastOperation,varargin))
    str = '(%s)';
else
    str = '%s';
end
end
