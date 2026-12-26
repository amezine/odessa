classdef DynamicalSystem < Model
    
    properties
        time
        state
        parameter
        input
        equation
    end
    
    methods % Setter Getter
        function set.parameter(obj,value)
            if isa(value,'Parameter')
                obj.parameter = value;
            elseif isnumeric(value)
                if isa(obj.parameter,'Parameter')
                    obj.parameter.set('value',value);
                else
                    obj.parameter = Parameter;
                    obj.parameter(1) = [];                    
                end
            elseif ischar(value)
                obj.parameter.set('name',value);                
            end
        end
        function set.state(obj,value)
            if isa(value,'State')
                obj.state = value;
            elseif isnumeric(value)
                obj.state.set('initial',value);
            elseif ischar(value)
                obj.state.set('name',value);                
            end
        end
        function set.input(obj,value)
            if isa(value,'Input')
                obj.input = value;
            elseif isnumeric(value)
                if isa(obj.input,'Input')
                    obj.input.set('value',value);
                else
                    obj.input = Input;
                    obj.input(1) = [];
                end
            elseif ischar(value)
                obj.input.set('name',value);
            end
        end
        function set.time(obj,value)
            if isa(value,'Time')
                obj.time = value;
            elseif isnumeric(value)
                if ~isa(obj.time,'Time')
                    obj.time = Time;
                end
                obj.time.set('sampling',value);
            elseif ischar(value)
                obj.time.set('name',value);                
            end
        end
    end
end
