% STATE class creates State objects

classdef State < Quantity
    
    properties (Dependent)
        initial  % Initial condition
        equation % State equation
    end
    
    properties (Hidden)
        initial_  = NaN
        equation_ = NaN
    end
    
    events
        initialSet
        equationSet
        Transition
        Derivation
    end
    
    methods % Constructor
        function state = State(varargin)
            state@Quantity(varargin{:});
        end
    end
    
    methods % Getter Setter
        function val = get.initial(obj)  ; val = obj.getInitial  ; end
        function val = get.equation(obj) ; val = obj.getEquation ; end
        
        function set.initial(obj,val)    ; obj.initial_  = val   ; notify(obj, 'initialSet')  ; end
        function set.equation(obj,val)   ; obj.equation_ = val   ; notify(obj, 'equationSet') ; end
        
        function val = getInitial(obj)
            if isnan(obj.initial_)
                obj.setDefaultInitial;
            end
            val = obj.initial_;
        end
        function val = getEquation(obj)  ; val = obj.equation_ ; end
        
        function varargout = initialize(obj,initial)
            % INITIALIZE Set initial value attributes of a state object
            [varargout{1:nargout}] = set(obj,'initial',initial);
        end
    end
    
    methods (Hidden) % Overloadable Methods
        function setDefaultInitial(obj) ; obj.initial_ = 1           ; end
    end    
    
    methods
        function boolean = isInitialized(obj)
            % isInitialized Return a boolean vector that specify if a
            %   value is affected to initial condition of the state object
            boolean = not(cellfun('isempty',{obj.initial}));
        end
        function result = diff(obj,varargin)
            result(size(obj)) = Derivative;
            for i = 1:numel(obj)
                result(i) = Derivative(obj(i),varargin{:});
            end
            addlistener(result,'DifferentialEquation',@obj.updateEquation);
        end
        function transposed = ctranspose(varargin) ; transposed = diff(varargin{:}); end
        function result = transition(obj,varargin)
            result(size(obj)) = Derivative;
            for i = 1:numel(obj)
                result(i) = Transition(obj,varargin{:});
            end
            addlistener(result,'TransitionEquation',@obj.updateEquation);
        end
        function updateEquation(obj,src,evtdata)
            for i = 1:length(obj)
                if isnan(obj(i).equation_)
                    obj(i).equation = Equation;
                end
            end
            obj.equation = src.equation_;
        end
        
    end
end
