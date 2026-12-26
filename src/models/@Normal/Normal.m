classdef Normal < Distribution
    
    properties
        data
        mean
        covariance
    end
    
    properties (Hidden)
        mean_
        covariance_
    end
    
    properties (Hidden)
        simulator
        learner
    end
    
    methods % Constructor
        function obj = Normal(mu,sigma,varargin)
            
            if nargin == 0 ; return ; end
            
            switch class(mu)
                case 'Parameter'
                    obj.mean = mu;
                    if isAssigned(mu)
                        obj.mean = [mu.value];
                    else
                        obj.mean = zeros(numel(mu),1);
                    end
                case 'double'
                    if numel(mu) == 1
                        temp = Parameter('mu');
                    else
                        temp = Parameter('mu',numel(mu));
                    end
                    temp.assign(mu);
                    obj.mean = temp(:);
                case 'char'
                    obj.mean = Parameter(mu);
                    obj.mean = 0;
                case 'cell'
                    obj.mean = Parameter(mu(:));
                    obj.mean = zeros(numel(mu),1);
                otherwise
                    error('Invalid type argument');
            end
            
            if nargin > 1
                N = size(sigma,1);
                assert(N==numel(mu));
                assert(N==size(sigma,2));
                switch class(mu)
                    case 'Parameter'
                        obj.covariance = sigma.copy;
                        if all(isAssigned(sigma))
                            obj.covariance = sigma;
                        else
                            obj.covariance.assign(eye);
                        end
                    case 'double'
                        if N == 1
                            temp = Parameter('sigma');
                        else
                            temp = Parameter('sigma',[N N]);
                        end
                        temp.assign(sigma);
                        obj.covariance = temp(:);
                    otherwise
                        error('Invalid type argument');
                end
            else
                N = numel(mu)
                if N == 1
                    temp = Parameter('sigma');
                else
                    temp = Parameter('Sigma',N,N);
                end
                obj.covariance = temp(:);
            end
            
            set(obj,varargin{:});
        end
    end
    
    methods % Setter Getter
        function normal = set.covariance(normal,value)
            if isempty(normal.covariance_)
                normal.covariance_ = Parameter('sigma','description','Covariance matrix');
            end  
            if isnumeric(value)
                normal.covariance_.assign(value);
            elseif ischar(value)
                normal.covariance_.rename(value);
            elseif isa(value,'Quantity')
                normal.covariance_ = value;
            end
        end        
        function normal = set.mean(normal,value)
            if isempty(normal.mean_)
                normal.mean_ = Parameter('mu','description','Mean');
            end            
            if isnumeric(value)
                normal.mean_.assign(value);
            elseif ischar(value)
                normal.mean_.rename(value);
            elseif isa(value,'Quantity')
                normal.mean_ = value;
            end
        end        
        function mu = get.mean(normal)          
            mu = [normal.mean_.value];
        end        
        function sigma = get.covariance(normal)
            N = numel(normal.mean);
            sigma = [normal.covariance_.value];
            sigma = reshape(sigma,N,N);
        end        
    end
    
    methods % Overloaded
        function setDefaultName(obj)        ; obj.name = 'Normal'                       ; end
        function setDefaultDescription(obj) ; obj.description = 'Gaussian Distribution' ; end
    end
    
end
