% unassign Remove value associated to a Quantity object
%
% Syntax
%   parameter.unassign()
%
% Input
%   parameter | Parameter | Parameter object to unassign
%
% Example
%   % Create of Parameter array object
%   P = Parameter('p',3,2);
%
%   % Assign a common value to all parameter
%   P.assign(rand(size(P)));
%
%   % Unassign the value of the Parameter objects
%   P.unassign();
%
% See Also
%   assign, table, isAssigned


function unassign(obj)
obj.set('value',[]);
end
