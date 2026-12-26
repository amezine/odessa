function removeData( obj, id_data)

switch class(id_data)
    case 'char'
        obj.data(obj.data == find(obj.data,id_data)) = [];
    case 'double'
        obj.data(id_data) = [];
    case 'Data'
        obj.data(obj.data == id_data) = [];
end

end
