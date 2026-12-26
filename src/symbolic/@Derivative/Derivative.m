% Derivative
%   Class for Derivative objects


classdef Derivative < Function
    
    properties (Dependent)
        order       % Order of derivation
        variable    % Derivated variable
        dependancie % Dependent variable of the derivation
    end
    
    properties (Hidden,Transient)
        equation_
    end
    
    properties (Hidden)
        order_       = NaN
        variable_    = NaN
        dependancie_ = NaN
    end
    
    events
        orderSet
        variableSet
        dependancieSet
        DifferentialEquation
    end
    
    methods % Constructor
        function obj = Derivative(variable,varargin)
            % Derivative Constructor of Derivative object
            %
            % Input
            %   variable    | Quantity  | Dependant variable that is derivated
            %   dependencie | Quantity  | Indenpendant variable of the derivation
            %   order       | numeric   | Derivation order
            
            if nargin == 0, formSpec = {}; end
            
            if nargin == 1
                if isa(variable,'Equation') || isempty(variable.name)
                    formSpec = {};
                else
                    formSpec = {'%s''',variable};
                    varargin{1} = Time;
                    varargin{2} = 1;
                end
            end
            
            if nargin == 2
                formSpec = {'Derivative(%s,%s)',variable,varargin{1}};
                varargin{2} = 1;
            end
            if nargin == 3
                if strcmp(varargin{1},'t') && varargin{2} == 2
                    formSpec = {'%s''''',variable};
                else
                    formSpec = {'Derivative(%s,%s,%s)',variable,varargin{1},varargin{2}};
                end
            end
            
            obj@Function(formSpec{:});
            
            if nargin == 1 && isa(variable,'Equation')
                obj.equation_ = variable
                return;
            end
            if nargin == 0 || isempty(variable.name) ; return; end
            
            obj.dependancie_ = varargin{1};
            obj.order_       = varargin{2};
            obj.variable_    = variable;
        end
    end
    
    methods
        function val = get.order(obj)        ; val = obj.order_       ; end
        function val = get.variable(obj)     ; val = obj.variable_    ; end
        function val = get.dependancie(obj)  ; val = obj.dependancie_ ; end
        
        function set.order(obj,value)        ; obj.order_       = value  ; notify(obj,'orderSet')       ; end
        function set.variable(obj,value)     ; obj.variable_    = value  ; notify(obj,'variableSet')    ; end
        function set.dependancie(obj,value)  ; obj.dependancie_ = value  ; notify(obj,'dependancieSet') ; end
    end
    
    methods
        function nextDerivate = ctranspose(obj)
            % ctranspose Construct a derivative object
            %
            % Syntax
            %   out = obj'
            %
            % Input
            %   obj | State | State variable object
            %
            % Output
            %   out | Derivative | return superior order derivative function
            
            var = obj.variable;
            nextDerivate = Derivative(var, obj.dependancie, obj.order + 1);
            addlistener(nextDerivate,'DifferentialEquation',@var.updateEquation);
        end
        function boolean = eq(obj1,obj2)
            if nargout ; boolean = builtin('eq',obj1,obj2) ; return ; end
            obj1(1).equation_ = Equation;
            for i = 1:numel(obj1)
                obj1(i).equation_ = Equation(obj1(i),obj2(i));
            end
            notify(obj1,'DifferentialEquation');
        end
        function d = Function(d) ; end
    end
    
end
