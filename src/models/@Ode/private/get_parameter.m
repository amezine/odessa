function [ parameter ] = get_parameter( obj )

parameter = obj.parameter;
if ~isempty(obj.parameter)
    parameter = [parameter.value];
end

end
