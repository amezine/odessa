% toTex
%   Return a string of the latex formulation of the ode
%
% Syntax
%   odeTex = ode.toTex();
%
% Input Argument
%   ode      | Ode    | Ordinary Differential Equation model
%
% Output Argument
%  odeTex    | String | String that contains latex translation of the model
%
% See also
%   Ode.toC | Ode.toMatlab | Ode.toMex


function modelTex = toTex(ode)

content = ode.eval(Latex('time'), Latex(ode.listVariable), Latex(ode.listParameter), Latex(ode.listInput));
modelTex = sprintf('$\n');
list = ode.listVariable;
for i = 1:length(content)
    modelTex = sprintf('%s\\dot{%s}  = %s\\\\ \n', modelTex,list{i}, content(i).name);
end
modelTex = sprintf('%s$', modelTex);

end
