function str = toMatlab(obj)
% TOMATLAB Returns string of a script that compute the right hand side of 
%   ordinary differential equation system
%
% Syntax
%   str = ode.toMatlab();
%
% Input
%   ode | Ode    | Ode to translate in matlab language
%
% Output
%   str | String | String that contains matlab formulation
%
% See also
%   Ode.toC | Ode.toMex | Ode.toTex

% initialisation of the string
str = '';

% assign states
states = obj.state;
for i = 1:length(states)
    s_i = states(i);
    str = sprintf('%s\n%s = state(%d);', str, s_i.formula, i);
end

% new line
str = sprintf('%s\n', str);

% assign parameters
parameters = obj.parameter;
for i = 1:numel(parameters)
    str = sprintf( '%s\n%s = parameter(%d);',str,parameters(i).formula,i);
end

% new line
if numel(parameters)
    str = sprintf('%s\n',str);
end

inputs = obj.input;
for i = 1:numel(inputs)
    str = sprintf( '%s\n%s = input(%d);',str,inputs(i).formula,i);
end

% new line
if numel(inputs)
    str = sprintf('%s',str);
end

% write equations
for i = 1:length(obj.equation)
    if isa(obj.equation(i).rightHandSide,'Expression')
        str = sprintf('%s\nOutput(%d) = %s;',str,i,obj.equation(i).rightHandSide.formula);
    else
        str = sprintf('%s\nOutput(%d) = %d;',str,i,obj.equation(i).rightHandSide);
    end
end

end
