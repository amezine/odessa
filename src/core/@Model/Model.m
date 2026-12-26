classdef Model < Entity
    % MODEL Abstract class for Model objects
    %
    % Model Properties:
    %   data        - Data embedded in the model
    %   learner     - Default learner called by learn() method
    %   simulator   - Default simulator called by simulate() methods
    %
    % Model Methods:
    %   simulate    - Simulate the model
    %   learn(data) - Learn the model from data
    %
    % See Also
    %   Okvar, Ode, SSM
    
    properties (Abstract = true)
        data        % Data embedded in the model
        learner     % Default learner called by learn() method
        simulator   % Default simulator called by simulate() methods        
    end
    
    properties
        output      % Function handle applied to the result of a simulation
        simulation
    end
    
    methods (Abstract = true)
        varargout = learn(model,data,varargin) % Learn
    end
    
    methods % Constructor
        function obj = Model(varargin)
            obj@Entity(varargin{:});
        end
    end
    
    methods
        function varargout = simulate(model, varargin)
            % SIMULATE Simulate the model
            if isempty(model.output)
                [varargout(1:nargout)] = model.simulator(varargin{:});return
            end
            
            switch nargin(model.output)
                case -1 % output function has a variable number of input arguments
                    [simulated(1:nargout)] = model.simulator(varargin{:});
                case 0  % output function has to need to simulate the model
                    [varargout{1:nargout}] = model.output(varargin{:});return
                otherwise
                    [simulated{1:nargin(model.output)}] = model.simulator(varargin{:});
            end
            
            [varargout{1:nargout}] = model.output(simulated{:});
        end
        
        function varargout = set(obj,varargin)
            [varargout{1:nargout}] = set@Entity(obj,varargin{:});
        end
    end
    
end
