classdef Experiment < Model
    % EXPERIMENT Represent an experiment apply to a system
    %   An Experiment defines the condition in which an experiment in performed.
    %
    % Experiment Properties:
    %   model    - Model object
    %   cost     - scalar positive
    %   modifier - function_handle
    %   observer - function_handle
    
    properties
        data        % Data embedded in the model
        learner     % Default learner called by learn() method
        simulator   % Default simulator called by simulate() methods
    end
    
    properties
        model       % model target
        cost = 0    % cost of the experiment (default 0)
        modifier    % function that simulates a perturbation on a Model
        observer    % function that defines the condition of observation
    end
    
    properties (Hidden)
        model_
    end
    
    methods % Constructor
        function obj = Experiment(varargin)
            % EXPERIMENT Construct Experimenter object
            %   An Experiment defines the condition in which an
            %   experiment in performed.
            %
            % Construction
            %   obj = EXPERIMENT()
            %   obj = EXPERIMENT(cost,modifier,observer)
            %   obj = EXPERIMENT('-PropertyName',PropertyValue)
            %
            % Input Arguments
            %   cost     | double          | cost of the experiment (default 0)
            %   modifier | function_handle | perturbation applied to the model (default identity)
            %   observer | function_handle | function applied to the simulated data (default identity)
            
            obj@Model(varargin{:});
                        
        end
        
        function varargout = plot(experiment,varargin)
            [varargout{1:nargout}] = plot(experiment.data,varargin{:});
        end
        
        function cost = get.cost(obj)
            cost = obj.cost;
        end
        
        function varargout = simulate(obj,varargin)
            % EXPERIMENT Modify a model, simulate it then get observation           
            
            % Simulate the modified model
            [varargout{1:nargout}] = simulate([obj.model],varargin{:});
            
            % Observe the simulated data
            switch nargout
                case 0
                    for i = 1:numel(obj)
                        if ~isempty(obj(i).observer)
                            obj(i).model.data = obj(i).observer(obj(i).model.data);
                        end
                        set(obj(i).model.data,'name',{obj(i).name});
                    end
                case 1
                    for i = 1:numel(obj)
                        if ~isempty(obj(i).observer)
                            varargout{1}(i) = obj(i).observer(varargout{1}(i));
                        end
                        varargout{1}(i).set('name',{obj(i).name});
                    end                    
                case 2
                    for i = 1:numel(obj)
                        if isempty(obj(i).observer)
                            varargout(1:end) = varargout(end:-1:1);
                        else
                            [varargout{1:2}] = obj(i).observer(varargout{1:nargout});
                        end
                    end
            end            
        end
        
        function varargout = simulate_(obj,varargin)
            % EXPERIMENT Modify a model, simulate it then get observation           
            
            % Simulate the modified model
            [varargout{1:nargout}] = simulate_([obj.model],varargin{:});
            
            % Observe the simulated data
            switch nargout
                case 0
                    for i = 1:numel(obj)
                        if ~isempty(obj(i).observer)
                            obj(i).model.data.simulations = obj(i).observer(obj(i).model.data.simulations);
                        end
                        set(obj(i).model.data.simulations,'name',{obj(i).name});
                    end
                case 1
                    for i = 1:numel(obj)
                        if ~isempty(obj(i).observer)
                            varargout{1}(i) = obj(i).observer(varargout{1}(i));
                        end
                        varargout{1}(i).set('name',{obj(i).name});
                    end                    
                case 2
                    for i = 1:numel(obj)
                        if isempty(obj(i).observer)
                            varargout(1:end) = varargout(end:-1:1);
                        else
                            [varargout{1:2}] = obj(i).observer(varargout{1:nargout});
                        end
                    end
            end            
        end        
        
        function varargout = learn(obj,varargin)
            [varargout{1:nargout}] = learn([obj.model],varargin{:});
        end
    end
    
end
