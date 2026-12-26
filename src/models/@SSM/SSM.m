classdef SSM < Model
    % SSM Class construct State Space Model object
    
    properties
        learner                             % Default learner for learn() method
        simulator                           % Default simulator for simulate() methods
        data
        process
        observation
        noise = Parameter('Covariance')
    end
    
    methods
        function obj = SSM(process, noise,varargin)
            if nargin == 0 ; return; end
            obj.process = process;
            obj.noise.set('value',noise);
            set(obj,varargin{:});
        end
        
        function varargout = learn(obj,data,M,P,varargin)
            [varargout{1:nargout}] = obj.process.learn(data,M,P,obj.noise.value,varargin{:});
        end
        
        function varargout = simulate(obj,varargin)
            [t,d] = simulate([obj.process],varargin{:});
            observed_data = TimeSeries(obj.observation(d')',t);            
            switch nargout
                case 0
                    plot(observed_data);
                case 1
                    varargout{1} = observed_data;
                    varargout{1}.set('name',{obj.name});
                case 2
                    [varargout{1}] = observed_data.time;
                    [varargout{2}] = observed_data.data;
            end
        end
    end
    
    methods (Hidden)
        function setDefaultName(obj)        ; obj.name_        = 'State Space Model'  ; end
    end
    
end
