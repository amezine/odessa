function [ input ] = get_input( obj )

input = obj.input;
if ~isempty(obj.input)
    input = input.value;
end

end
