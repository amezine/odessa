function bool = isconstant(q)
bool = isnumeric(q) || isa(q, 'Constant');
end
