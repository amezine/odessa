% Protein Class for Protein object
classdef Protein < Specie
    
    methods % Constructor
        function protein = Protein(varargin)
            protein@Specie(varargin{:});
        end
    end
    
    methods % Getter Setter
        function setDefaultUnit(obj)        ; obj.unit_ = 'nM'                           ; end
        function setDefaultDescription(obj) ; obj.description_ = 'Protein Concentration' ; end
    end
    
end
