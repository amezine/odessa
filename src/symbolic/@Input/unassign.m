% unassign Remove value associated to a Parameter object
%
% Syntax
%   parameter.unassign()
%
% Input
%   parameter | Parameter | Parameter object
%
% Output
%   None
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
%   assign, view, isAssigned


function unassign(obj)

obj.assign([]);
notify(obj,'setValue');

end
