classdef Distribution < Model    
    
    methods (Abstract = true)
        result = rand(distribution,varargin)
        result = density(distribution,varargin)
    end
end
