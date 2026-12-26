classdef NelderMead < Learner
    
    properties
        objective      % Objective function  
        rho = 1
        chi = 2
        psi = 0.5
        sigma = 0.5
    end
    
    methods
        function obj = NelderMead(objective, varargin)
            assert(isa(objective, 'function_handle') || isa(objective, 'Function'))
            if isa(objective, 'Function')
                objective = objective.function_handle;
            end
            obj.objective = objective;
            set_(obj, varargin{:});
        end
        function varargout = run(obj, x)
            objective = obj.objective;
            
            rho = obj.rho;
            chi = obj.chi;
            psi = obj.psi;
            sigma = obj.sigma;
            
            x = x(:);
            N = numel(x);
            
            simplex = zeros(N,N+1);
            evaluations = zeros(N+1,1);
            
            simplex(:,1) = x;
            evaluations(1) = objective(x);
            
            for i = 1:N
                y = x;
                if y(i) ~= 0
                    y(i) = (1 + 0.05)*y(i);
                else
                    y(i) = 0.00025;
                end
                simplex(:,i+1) = y;
                x(:) = y; f = funfcn(x,varargin{:});
                evaluations(i+1,1) = f;
            end
            
        end
        
    end
    
end
