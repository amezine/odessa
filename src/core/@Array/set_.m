function set_(obj,varargin)

obj = obj(1);
obj = obj.objects;

nobj = numel(obj);
sobj = size(obj);

for i = 1:2:nargin-1
    val = varargin{i+1};
    prop = varargin{i};
    if isprop(obj{1}, [prop '_'])
        prop  = [prop '_'];%#ok
    end
    
    if ischar(val)
        val = {val};
    end
    
    if (any(sobj~=size(varargin{i+1})))
        switch numel(val)
            case 0
                for j = 1:nobj
                    obj{j}.(prop) = [];
                end
                continue
            case 1
                if iscellstr(val)
                    for j = 1:nobj
                        obj{j}.(prop) = val{1};
                    end
                else
                    for j = 1:nobj
                        obj{j}.(prop) = val;
                    end
                end
                continue
            case nobj
                val = reshape(val,sobj);
        end
    end
    
    if iscell(val)
        for j = 1:nobj
            obj{j}.(prop) = val{j};
        end
    else
        for j = 1:nobj
            obj{j}.(prop) = val(j);
        end
    end
end

end
