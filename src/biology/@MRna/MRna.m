classdef MRna < Specie
    % MRNA Construct MRna object
    methods
        function mrna = MRna(varargin)
            mrna@Specie(varargin{:});
        end
    end
    
    methods % Getter Setter
        function setDefaultUnit(obj)        ; obj.unit_ = 'nM'                                                 ; end
        function setDefaultDescription(obj) ; obj.description_ = 'Messenger RNA Concentration' ; end
    end    
end
