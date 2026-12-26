classdef Ode < DynamicalSystem
    % ODE Represent an Ordinary Differential Equation
    %
    % Ode properties:
    %	parameter   - parameter of the equation
    %	state       - variable integrated
    %	time        - information about time
    %	input       - input of the equation
    %
    % Ode methods:
    %	Ode         - Construct of Ode object
    %	simulate    - Integrate differential equation and return timeseries
    %	writeMex    - Construct a mex interface to solve the ode with Sundials
    %	write       - Construct a solver in a matlab function
    
    properties
        network   % Represent Interaction between states
        data      % Data in a struct
        learner   % Learner object called by Ode.learn to solve the ode
        simulator % function called by Ode.simulate to solve the ode
    end
    
    properties
        path = '' % Path to the simulator function
    end
    
    methods % Constructor
        function obj = Ode(varargin)
            % Ode Construct Ode Object
            %   represents an Ordinary Differential Equation
            %
            % Syntax
            %   ode = Ode()
            %   ode = Ode(X)
            %   ode = Ode(A, constructor)
            %
            % Description
            %   ode = Ode() is default constructor.
            %
            %   ode = Ode(X) where X is State vector build the Ode object
            %   from the state equation.
            %
            %   A can be a matrix of size [N,N,1] or [N,N,2].
            %   if A(i,j) = 1  , node i activate node j
            %   if A(i,j) = -1 , node i inhibate node j
            %   if A(i,j) = 0  , node i don't influence node j
            %   if A(i,j) = NaN, node i can potentially activate or inhibate node j
            %
            %   @constructor is a function_handle called as Network = constructor(A)
            %   that interpret matrix to build a Network. you can call hill.m, ssystem.m
            %   or define yourself the function. A network is constitued of
            %   a structure of several State objects
            %
            % Input Argument
            %   X           | State           | State variable to integrate containing differential Equation
            %   A           | double          | Incidence matrix that is interpreted to generate an ode system
            %   constructor | function_handle | Interpreter such that X = interpret(A) is valid ode equation system
            %
            % See Also
            %   Model
            
            % Default constructor
            if nargin == 0, return; end
            
            if isa(varargin{1},'Ode')
                prop = properties(obj);
                for i = 1:length(prop)
                    obj.(prop{i}) = varargin{1}.(prop{i});
                end
                return
            end
            
            obj.data = struct('simulations',[],'observations',[],'rmse',[],'meanParameters',[],'covParameters',[],'covNoise',[]);
            
            % Network Construction
            obj.network = Network(varargin{:});
            nodes = Array(obj.network.nodes);
            
            % Extract Argument
            obj.equation  = vertcat(nodes.equation);
            lhs           = [obj.equation.leftHandSide];
            obj.state     = vertcat(lhs.variable);
            
            [obj.parameter obj.input obj.time] = classify(vertcat(obj.equation.argin),'Parameter','Input','Time');
            
            % Sort Argument by name
            obj.parameter = obj.parameter.sortNat();
            obj.input = obj.input.sortNat();
            
            if isempty(obj.time)
                obj.time = Time([0 1]);
            end
            
            obj.learner = UKF;
        end
    end
    
    methods % Setter Getter
        function set.simulator(obj,simulator)
            obj.simulator = simulator;
        end
        function setDefaultName(obj)        ; obj.name = 'Ode'                                         ; end
        function setDefaultDescription(obj) ; obj.description = 'Ordinary Differential Equation Model' ; end
    end
    
    methods
        function updateEquation(obj, evtData, Source)
            for i = 1:numel(obj.state)
                if obj.state(i) == evtData
                    obj.equation(i) = evtData.equation;
                    return
                end
            end
        end
        function [fileName,functionName] = makeFile(obj,extension,varargin)
            if nargin == 2, varargin = {''};end
            [folderName functionName] = fileparts(strcat(varargin{:}));
            if isempty(functionName)
                functionName = obj.name;                          % default file name
            end
            if isempty(folderName)
                folderName = [pwd '/MODELS'];                     % default folder name
            end
            functionName = [functionName upper(extension)];
            file = [functionName '.' extension];
            clear(file)
            [junk,junk] = mkdir(folderName);
            fileName = fullfile(folderName,file);
            addpath(fullfile(folderName),'-begin');
        end
        function list = listing(obj,property)
            prop = obj.(property);
            nbElements = numel(obj.(property));
            list = cell(nbElements,1);
            for i = 1:nbElements
                list{i,1} = prop(i).name;
            end
        end
        function list = listParameter(ode)
            % LISTPARAMETER Return in a cell of strings the list of the
            %   parameters names of the ode
            %
            % Syntax
            %   list = ode.listParameter();
            %
            % Input
            %   ode  | Ode | Ordinary differential equation
            %
            % Output
            %   list | cell of string | list of all parameter names
            %
            % See Also
            %   ode.listVariable | ode.listInput
            
            if isempty(ode.parameter)
                list = {};
            else
                list = {ode.parameter.name};
                list = list(:);
            end
        end
        function list = listVariable(ode)
            % LISTVARIABLE return in a cell of strings the list of the
            %   parameters names of the ode
            %
            % Syntax
            %   list = ode.listVariable();
            %
            % Input
            %   ode  | Ode | Ordinary differential equation
            %
            % Output
            %   list | cell of string | list of all parameter names
            %
            % See Also
            %   ode.listParameter | ode.listInput
            
            if isempty(ode.state)
                list = {};
            else
                list = {ode.state.name};
                list = list(:);
            end
        end
        function list = listInput(ode)
            % listInput
            %   return in a cell of strings the list of the
            %   parameters names of the ode
            %
            % Syntax
            %   list = ode.listInput();
            %
            % Input
            %   ode  | Ode | Ordinary differential equation
            %
            % Output
            %   list | cell of string | list of all parameter names
            %
            % See Also
            %   ode.listParameter | ode.listVariable
            
            if isempty(ode.input)
                list = {};
            else
                list = {ode.input.name};
                list = list(:);
            end
        end
        function Output = eval(obj,t,state,parameter,input)
            Output = CQuantity;
            Output(length(obj.equation)) = CQuantity;
            eval(obj.toMatlab());
        end
        function listen(ode)
            for i = 1:numel(ode)
                for j = 1:length(ode(i).state)
                    sj = ode(i).state(j);
                    sj.listen(ode(i).state);
                    addlistener(sj,'NewEquation',@ode.updateEquation);
                end
            end
            
        end
        function ignore(ode)
            for i = 1:numel(ode)
                for j = length(ode(i).equation)
                    ode(i).equation(j).ignore();
                end
            end
        end
        function synchronize(ode)
            t = ode(1).time;
            for i = 2:numel(ode)
                ode(i).time = t;
            end
        end
    end
    
    methods (Hidden)
        function varargout = simulate_(obj,varargin)
            % SIMULATE Simulate the model and return the output
            %
            % Syntax
            %   [time, y] = ode.SIMULATE_(time, init, param, input)
            %   [ts] = ode.SIMULATE_(...)
            %   ode.SIMULATE_(...)
            %
            % Description
            %   [time, y] = ode.SIMULATE_(time, init, param, input) solve
            %   the ode and return time and the corresponding output
            %
            %   [ts] = ode.SIMULATE_(...) return the result in Timeseries 
            %   object
            %
            %   ode.SIMULATE_(...) plot the result and save the result in 
            %   ode.data.simulation
            %
            % Input Arguments
            %   ode   | Ode    | Ordinary Differential Equation object
            %   time  | double | Real vector of simulated points
            %   init  | double | Initial State Value
            %   param | double | Parameter Value
            %   input | double | Input value
            
            
            if nargout == 0 && nargin > 1 && isa(varargin{1},'Data')
                d = varargin{1};
                varargin = varargin(2:end);
            else
                d = [];
            end
            
            for i = 1:numel(obj)
                ode = obj(i);
                
                switch nargout
                    case 0
                        try
                            [time,simulation] = ode.simulator(varargin{:});
                        catch E
                            if isempty(ode.simulator)
                                ode.write;
                                [time,simulation] = ode.simulator(varargin{:});
                            else
                                error(E.message);
                            end
                        end
                        if isempty(d)
                            d = TimeSeries(simulation',time);
                            ode.data = d;
                            d.name  = ode.name;
                            d.label = ode.listVariable;
                            d.plot;
                        else
                            d.newsample(simulation',time)
                        end
                        
                        addlistener(ode,'nameSet',@rename);
                    case 1
                        try
                            [time,simulation] = ode.simulator(varargin{:});
                        catch E
                            if isempty(ode.simulator)
                                ode.write;
                                [time,simulation] = ode.simulator(varargin{:});
                            else
                                error(E.message);
                            end
                        end
                        varargout{1}(i)   = TimeSeries(simulation',time);
                        varargout{1}(i).name  = ode.name;
                        varargout{1}(i).label = ode.listVariable;
                    otherwise
                        try
                            [varargout{1:nargout}] = ode.simulator(varargin{:});
                        catch E
                            if isempty(ode.simulator)
                                ode.write;
                                [varargout{1:nargout}] = ode.simulator(varargin{:});
                            else
                                error(E.message);
                            end
                        end
                end
                
            end
            
            function rename(src,evtData)
                src.simulation.name = ode.name;
            end
            
        end
    end
    
end
