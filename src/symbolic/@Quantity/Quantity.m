classdef Quantity < Expression
    
    properties (Dependent)
        value % Current Value of the Quantity object
        min   % Minimum value
        max   % Maximum value
        unit  % Unit of measurement
        data  
    end
    
    properties (Hidden)
        value_ = NaN
        min_   = NaN
        max_   = NaN
        unit_  = NaN
        data_  = NaN
    end
    
    events
        valueSet
        minSet
        maxSet
        unitSet
    end
    
    methods % Constructor
        function obj = Quantity(arg_one,varargin)
            % default constructor
            if nargin == 0 ; return ; end
            
            switch class(arg_one)
                case 'char'
                    switch nargin
                        case 1
                            obj.formula_ = arg_one; return
                        otherwise
                            arg_two = varargin{1};
                            if ischar(arg_two)
                                obj.formula_ = arg_one;
                            else
                                constructor = str2func(class(obj));
                                varargin(1) = [];
                                if issparse(arg_two) || islogical(arg_two)
                                    [i,j] = find(arg_two);
                                    k = [i,j]';
                                    if isempty(k)
                                        obj = constructor(); return
                                    end
                                    content = textscan(sprintf([arg_one '_%d_%d '],k(:)),'%s');
                                    content = content{:};
                                else
                                    dim = arg_two;
                                    m = dim(1);
                                    if numel(dim) > 1
                                        n = dim(end);
                                        [i,j] = find(ones(m,n));
                                        if m == 1
                                            k = [i',j']';
                                        else
                                            k = [i,j]';
                                        end
                                        content = textscan(sprintf([arg_one '_%d_%d '],k(:)),'%s');
                                        content = reshape(content{:},m,n);
                                    else
                                        content = textscan(sprintf([arg_one '_%d '],1:m),'%s');
                                        content = content{:};
                                    end
                                end
                                obj = constructor(content);
                            end
                    end
                case 'double'
                    obj.formula_ = num2str(arg_one);
                    obj.value_   = arg_one;
                case 'cell'
                    constructor = str2func(class(obj));
                    [m,n] = size(arg_one);
                    obj(m,n) = constructor();
                    [obj(:).formula_] = arg_one{:};
                otherwise
                    constructor = str2func(class(obj));
                    obj = constructor(arg_one.formula_);
            end
            set_(obj,varargin{:});
        end
    end
    
    methods % Setter Getter
        function val = get.value(obj) ; val = obj.getValue; end
        function val = get.min(obj)   ; val = obj.getMin  ; end
        function val = get.max(obj)   ; val = obj.getMax  ; end
        function val = get.unit(obj)  ; val = obj.getUnit ; end
        
        function set.value(obj,val)  ; obj.value_ = val ; notify(obj,'valueSet'  ); end
        function set.min(obj,val)    ; obj.min_   = val ; notify(obj,'minSet'    ); end
        function set.max(obj,val)    ; obj.max_   = val ; notify(obj,'maxSet'    ); end
        function set.unit(obj,val)   ; obj.unit_  = val ; notify(obj,'unitSet'   ); end
        
        function val = getValue(obj)
            for i = find(isnan([obj.value_]))
                obj(i).setDefaultValue;
            end
            val = [obj.value_];
            if ~isempty(val)
                val = reshape(val,size(obj));
            end
        end
        function val = getMin(obj)
            if isnan(obj.min_)
                obj.setDefaultMin;
            end
            val = obj.min_ ;
        end
        function val = getMax(obj)
            if isnan(obj.max_)
                obj.setDefaultMax;
            end
            val = obj.max_;
        end
        function val = getUnit(obj)
            if isnan(obj.unit_)
                obj.setDefaultUnit;
            end
            val = obj.unit_;
        end
    end
    
    methods (Hidden) % Overloadable Methods
        function setDefaultValue(obj) ; obj.value_ = 1           ; end
        function setDefaultMin(obj)   ; obj.min_   = 0           ; end
        function setDefaultMax(obj)   ; obj.max_   = 1           ; end
        function setDefaultUnit(obj)  ; obj.unit_  = 'unitless'  ; end
        function setDefaultName(obj)  ; obj.name_  = obj.formula ; end
    end
    
    methods
        function sprintf(obj,varargin)
            sprintf(obj.format_,obj);
        end
        
        function varargout = ge(obj1,obj2)
            if nargout
                [varargout{1:nargout}] = quantify('%s >= %s',obj1,obj2) ;
            else
                obj1.set('max',obj2);
            end
        end
        
        function varargout = le(obj1,obj2)
            if nargout
                [varargout{1:nargout}] = quantify('%s <= %s',obj1,obj2);
            else
                obj1.set('max',obj2);
            end
        end
        
        function varargout = gt(obj1,obj2)
            if nargout
                [varargout{1:nargout}] = quantify('%s > %s',obj1,obj2);
            else
                obj1.set('min', obj2);
            end
        end
        
        function varargout = lt(obj1,obj2)
            if nargout
                [varargout{1:nargout}] = quantify('%s < %s',obj1,obj2);
            else
                obj1.set('max', obj2);
            end
        end
    end
    
end
