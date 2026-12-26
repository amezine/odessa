function c = commonclass(obj)

% Get The set of class and super classes
ci = unique(classes(obj));
super = cell(numel(ci),1);
for i = 1:numel(ci)
    super{i} = [ci{i};superclasses(ci{i})];
end
allClasses = unique(cat(1,super{:}));

% Sort Hierarchically the classes
for i = numel(allClasses):-1:1
    if isempty(superclasses(allClasses{i}))
        f{i} = 0;
    else
        f{i} = ismember(allClasses,superclasses(allClasses{i}));
    end
end
[junk,index] = sort(cellfun(@sum,f));%#ok
allClasses = allClasses(index);


% Determine 
i = 2;
while i <= numel(allClasses) && all(cellfun(@(s) ismember(allClasses(i),s),super));    
    i = i + 1;
end
c = allClasses{i-1};

end
