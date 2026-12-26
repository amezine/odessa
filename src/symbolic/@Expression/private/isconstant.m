function bool = isconstant(q)
bool = ~isa(q,'Expression') || isConstant(q);
end
