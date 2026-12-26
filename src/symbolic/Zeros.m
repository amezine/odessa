function zeros = Zeros(varargin)

k = find(cellfun('isclass',varargin,'char'),1,'first');

if k
    size = varargin(1:k-1);
    if isodd(nargin - k + 1)
        class = varargin{k};
        varargin = varargin(k+1:end);
    else
        class = 'Quantity';
        varargin = varargin(k:end);
    end
else
    class = 'Quantity';
    size = varargin;
    varargin = {};
end

switch numel(size{1})
    case 0
        size = {1};
    case 1
        size = [size,size];
end

constructor = str2func(class);
zeros(size{:}) = constructor();

if numel(zeros) > 1 % I add this two instruction to avoid the problem of duplicate object.
    zeros(1) = constructor();
end

set_(zeros,'formula','0','name','Zero',varargin{:});

end
