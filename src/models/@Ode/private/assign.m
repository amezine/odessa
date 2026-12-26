function assign(x)

for k = 1:numel(x)
    assignin('caller',x(k).name,x(k));
end

end
