classdef Variable < Quantity
    % VARIABLE Class that represent variable
    
    methods
        function obj = Variable(varargin)
            obj@Quantity(varargin{:});
        end
    end
    
end
