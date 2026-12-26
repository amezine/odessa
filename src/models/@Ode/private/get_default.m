function [ default,indexFixParam ] = get_default( obj )

if isempty([obj.time.sampling])
    obj.time = 0:10;
end

default.time = [obj.time.sampling];

if isempty(obj.input)
    default.input     = [];
else
    default.input     = [obj.input.value];
end

if isempty(obj.state)
    default.state   = [];
else
    default.state   = [obj.state.initial];
end
if isempty(obj.parameter)
    default.parameter = [];
else
    indexFixParam     = obj.parameter.isAssigned;
    default.parameter = [obj.parameter(indexFixParam).value];
end


end
