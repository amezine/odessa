function removeModel( obj, id_model)

switch class(id_model)
    case 'char'
        obj.model(obj.model == find(obj.model,id_model)) = [];
    case 'double'
        obj.model(id_model) = [];
    case 'model'
        obj.model(obj.model == id_model) = [];
end

end
