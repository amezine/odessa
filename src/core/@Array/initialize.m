function newObj = initialize(obj,val)

if nargout
    newObj = set(obj,'initial',val);
else
    set(obj,'initial',val);
end

end
