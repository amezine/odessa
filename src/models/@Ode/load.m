function load(model,varargin)

switch class(varargin{1})
    case 'char'        
        fields = varargin(1:2:end);
        values = varargin(2:2:end);
        
        index = ismember(fields,{'tspan','observations','meanParameters','covParameters','covNoise'});
        
        fields = fields(index);
        for i = 1:length(fields)
            model.data.(fields{i}) = values{i};
        end
    case 'struct'
        model.data = varargin{1};
end

end
