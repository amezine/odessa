% isAssigned Return true is a value is affected to a Quantity object
%
% Syntax
%   boolean = quantity.isAssigned()
%   boolean = quantity.isAssigned(property)
%
% Input
%   quantity | Quantity | Quantity object for which you want determine
%                         if it is assigned
%   property | char     | (default = 'value') property to evaluate
%
% Output
%   boolean | logical | true if it is assigned, else false
%
% See Also
%   assign, unassign, table


function boolean = isAssigned(obj,property_name)

if nargin == 1
    property_name = 'value';
end

boolean = not(cellfun('isempty',{obj.(property_name)}));

end
