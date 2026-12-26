% TRANSITION Construct transition object


classdef Transition < Function
    
    properties
        variable
        step
    end
    
    properties (Hidden,Dependent)
        equation
        variable_
        step_
    end
    
    events
        variableSet
        stepSet
        TransitionEquation
    end
    
    methods % Constructor        
        function transition = Transition(variable,step)
            % Input
            %   variable    | dependant variable that is derivated
            %   order       | order of derivation
            %   dependencie | indenpendant variable of the derivation
            
            if nargin == 0, formSpec = {}; end
            
            if nargin == 1
                step = Time + 1;
            end
            
            if nargin ~= 0
                formSpec = {'%s(%s)',variable,step};
            end
            
            transition@Function(formSpec{:});
            
            if nargin == 0, return; end
            transition.variable_ = variable;
            transition.step_     = step;
        end
    end
    
    methods %Getter Setter
        function set.step_(obj,step)         ; obj.step = step ; end
        function set.variable_(obj,variable) ; obj.variable = variable ; end
        function set.step(obj,step)          ; obj.step = step         ; notify(obj,'stepSet')     ; end
        function set.variable(obj,variable)  ; obj.variable = variable ; notify(obj,'variableSet') ; end
    end
    
    methods
    end
    
    methods
        function result = eq(q1,q2)
            result(size(q1)) = Equation;
            for i = 1:numel(q1)
                result(i) = Equation(q1(i),q2(i));
                q1(i).equation = result;
            end
            notify(q1,'TransitionEquation');
        end
    end    
end
