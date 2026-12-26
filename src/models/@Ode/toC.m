function str = toC(ode)
% TOC Return a content of the right hand side of the ode in a string written
%   in langage C 
%
% Syntax
%   str = ode.toC();
%
% Input Argument
%   ode   | Ode    | Ordinary Differential Equation based Model
%
% Output Argument
%   str | String | string that contains C translation of the model
%
% See also
%   Ode.toTex | Ode.toMatlab | Ode.toMex

rhs = ode.eval(C('time'),C('state'),C('parameter'),C('input'));

head = sprintf('void rhs(double Output[],double time[],double state[],double parameter[],double input[]) {\n\n');
body = sprintf(sprintf('\t Output[%d] = %%s;\n',0:length(ode.state)-1),rhs.formula);

str = sprintf('%s\n%s}', head, body);


end
