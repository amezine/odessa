classdef  Parameter < Quantity
    % PARAMETER Create Parameter objects
    %   Quantity that characterize some inherent properties of a system, or
    %   an argument of a given function.
    %
    % Parameter constructor:
    %   parameter = Parameter() is default constructor
    %
    %   parameter = Parameter('name') construct a parameter named
    %   name.
    %
    %   parameter = Parameter({'name1','name2',...,'namen'})
    %   create an matrix of Parameter with the same size than the cell of 
    %   strings
    %
    %   parameter = Parameter('name',m) create a vector of Parameter
    %   whose element are called name_i for i = 1..m
    %
    %   parameter = Parameter('name',[m n]) create a matrix of Parameter
    %   whose element are called name_i_j for i = 1..m and for j = 1..n
    
    methods % Constructor
        function obj = Parameter(varargin)
            obj@Quantity(varargin{:});
        end
    end
    
    methods (Static) % Predefined kinectic parameter
        function [rho,gamma,kr,kp,g,h] = reactionConstant
            rho = Parameter('rho');
            rho.describe('Repressor strenght');
            
            gamma = Parameter('gamma');
            gamma.describe('Promotor strenght');
            
            kr = Parameter('kr');
            kr.describe('Constant of mRNA degradation');
            
            kp = Parameter('kp');
            kp.describe('Constant of protein degradation');
            
            g = Parameter('g');
            g.describe('Interactive affectivity');
            
            h = Parameter('h');
            h.describe('Interactive affectivity');
        end
        function [km,Vmax] = michaelisConstant
            km = Parameter('Km',...
                'unit', 'mol / L',...
                'description',['Concentration of substrate at which the rate of reaction \n'...
                'reach the half of maximal rate']);
            Vmax = Parameter('Vmax',...
                'unit', 'mol / (L * s)',...
                'description','Limiting value of substrate saturation');
        end
        function [Kd,n] = hillConstant
            Kd = Parameter('Kd');
            Kd.convert('mol / L');
            Kd.describe('Dissociation constant');
            
            n = Parameter('n');
            n.convert('mol / (L * s)')
            n.describe('Hill coefficient');
        end
        function [alpha,beta,g,h] = ssystemConstant
            alpha = Parameter('alpha');
            alpha.convert('nM / L')
            alpha.describe('Rate constance')
            
            beta = Parameter('beta');
            beta.convert('nM / L');
            beta.describe('Rate constance')
            
            g = Parameter('g');
            g.describe('Interactive affectivity');
            
            h = Parameter('h');
            h.describe('Interactive affectivity');
        end
    end
end
