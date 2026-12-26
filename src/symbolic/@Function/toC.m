function [content signature] = toC(obj)
% TOC Convert a Function object to C
%
% Syntax
%   str_c = func.toC();
%
% Input Argument
%   func   | Function | Symbolic Function object
%
% Output Argument
%   str_c  | String   | String that contains C translation of the model
%
% See also
%   Function.toTex, Function.toMatlab, Function.toMex

OUTPUT = Variable('OUTPUT');
obj = Equation(OUTPUT,obj);
cquantities(obj.argin.formula);
OUTPUT.dimension = 1;

type = cellfun(@(x) class(x), {obj.argin.value}, 'UniformOutput', false);
name = {obj.argin.name};
name{strcmp(name,'OUTPUT')} = ['*' name{strcmp(name,'OUTPUT')}];
temp = [type;name];
signature = sprintf('%s %s, ', temp{:});

content = sprintf('void f(%s) {\n\n', signature(1:end-2));
content = sprintf('%s\t%s;\n', content, num2str(eval(obj.formula)));
content = sprintf('%s\n}', content);

end
