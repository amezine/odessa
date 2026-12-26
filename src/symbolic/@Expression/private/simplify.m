function varargout = simplify(obj,simplification)

formula = cell(numel(obj),1);

if nargout == 0
    for i = 1:numel(obj)
        formula{i} = num2str(simplification(i));
        if isa(obj(i),'Function')
            obj(i).formula_ = formula{i};
            obj(i).format_  = '%s';
            if isa(simplification(i),'Expression')
                obj(i).argin_ = getArgin(simplification(i));
            else
                obj(i).argin_ = {};
            end
        end
    end
    varargout = formula;
else
    varargout{1} = Function('%s',simplification);
end

end
