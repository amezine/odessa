function removeExperiment( obj, id_experiment)

switch class(id_experiment)
    case 'char'
        obj.experiment(obj.experiment == find(obj.experiment,id_experiment)) = [];
    case 'double'
        obj.experiment(id_experiment) = [];
    case 'experiment'
        obj.experiment(obj.experiment == id_experiment) = [];
end

end
