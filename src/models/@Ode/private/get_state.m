function [ state ] = get_state( obj )

state = obj.state;
if ~isempty(obj.state)
    state = [state.initial];
end

end
