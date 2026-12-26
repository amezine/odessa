function rename(obj,varargin)
% RENAME Modify the name of an entity or an array of entity
%
% Syntax
%   entity.rename(name)
%   rename([entity1 entity2],name1,name2)
%   rename([entity1 ... entityN],name1,...,nameN)
%
% Input
%   entity | Entity | Entity object
%   name   | char   | name given to all parameter
%
% Example
%   % Creation of an array of Parameter objects
%   P = Parameter('p', 5);
%
%   % Display parameter table in a figure
%   P.table();
%
%   % Renaming of name of P
%   P.rename('a','b','c','d','e');
%
% See Also
%   set, table, assign, unassign

if nargin == 1
    varargin = inputname(1);
end
set(obj,'name',varargin);

end
