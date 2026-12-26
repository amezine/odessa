function [varargout] = classify(obj,varargin)
% CLASSIFY Return the elements of an heterogeneous object of a class
%
% Syntax
% [elementOfClassA,elementOfClassB] = classify(array, {classA. classB})

obj = obj(1).objects;
varargout = cellfun(@(x) elementOfClass(obj,x),varargin,'UniformOutput',false);

end

function element = elementOfClass(cellObjects,className)
index   = cellfun('isclass',cellObjects,className);
element = sort(unique(vertcat(cellObjects{index})));
end
