function varargout =  assign(obj,value)
% Assign Set the value attributes of a Quantity object
%
% Syntax
%   parameter.assign(value)
%
% Input Argument
%   x      |    M x N Quantity | Quantity object to assign
%   value  |    M x N double   | numerical value assigned to the quantity
%
% Example
%   % Create of Parameter array object
%   P = Parameter('p',3,2);
%
%   % Display the Parameter object created
%   P.table();
%
%   % Assign a common value to all parameter
%   P.assign(0);
%
%   % Assign a specific value to each parameter
%   P.assign([1 2 3 4 5 6]);
%   P.assign([1 2;3 4;5 6])
%
% See Also
%   unassign, table

[varargout{1:nargout}] = set(obj,'value',value);
end
