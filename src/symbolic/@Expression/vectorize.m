function varargout = vectorize(quantity)

[varargout{1:nargout}] = set(quantity,'name',vectorize(quantity.name));

end
