function [ time ] = get_time( obj )

time = obj.time;
if ~isempty(obj.time)
    time = [time.sampling];
end

end
