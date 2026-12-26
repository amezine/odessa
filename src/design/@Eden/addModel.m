function addModel( eden, varargin)

if nargin > 2
    for i = 1:numel(varargin)
        eden.addModel(varargin{i});
    end
    return
end

id_model = varargin{1};

switch class(id_model)
    case 'char'
        experiment = find([eden.experiment],id_model);
    case 'double'
        experiment = eden.experiment(id_model);
    otherwise
        experiment = id_model;
end

eden.experiment(eden.experiment == experiment) = [];
eden.budget = eden.budget - sum([experiment.cost]);
eden.model = [eden.model(:);experiment(:)];

end
