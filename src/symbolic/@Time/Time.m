classdef Time < Quantity
    % TIME Class that represent a time variable
    %
    % Time properties:
    %   sampling    - ordered sequence of time
    %
    % Time methods:
    %   Time/Time   - Time Construct
    %
    % See Also
    %   Quantity
    
    properties (Dependent)
        sampling % Subset of time value
    end
    
    properties (Hidden)
        sampling_ = NaN
    end
    
    events
        samplingSet
    end
    
    methods % Constructor
        function obj = Time(varargin)
            % TIME Construct a Time object
            %
            % Synthax
            %   time = time()
            %   time = Time(sampling)
            %
            % Description
            %   time = Time(sampling) constructs a time object and specify a sampling
            %
            %   time = Time() is default constructor. it construct an empty
            %   time object. The name attributes is always 't'
            %
            % See Also
            %   Quantity
            
            obj@Quantity('t');
            set_(obj,'name','t');
            
            if nargin == 0 ; return ; end
            switch class(varargin{1})
                case 'double'
                    obj.sampling_ = unique(varargin{1});
                    obj.min_      = obj.sampling(1);
                    obj.max_      = obj.sampling(end);
                    set_(obj,varargin{2:end});
                case 'char'
                    set_(obj,varargin{:});
            end
        end
    end
    
    methods % Setter Getter
        function val = get.sampling(obj) ; val = getSampling(obj) ; end
        function val = getSampling(obj)
            if isnan(obj.sampling_)
                setDefaultSampling(obj);
            end
            val = obj.sampling_;
        end
        function set.sampling(obj, val)
            val = unique(val);
            obj.sampling_ = val;
            notify(obj,'samplingSet');
        end
        
        function set.sampling_(obj, val)
            obj.sampling_ = val;
            if isempty(val) ; return ; end
            obj.max_ = val(end);
            obj.min_ = val(1);
        end
    end
    
    methods (Hidden) % Overloadable Setter Getter
        function setDefaultSampling(obj)
            obj.sampling_ = obj.min:obj.max;
        end
    end
    
    methods (Hidden) % Overloaded Setter Getter
        function setDefaultDescription(obj) ; obj.description_ = 'Time' ; end
        function setDefaultName(obj)        ; obj.name_  = 't'          ; end
        function setDefaultUnit(obj)        ; obj.unit_  = 's'          ; end
        function setDefaultValue(obj)       ; obj.value_ = obj.min      ; end
        function setDefaultMax(obj)         ; obj.max_   = obj.min+1    ; end
    end
    
    methods
        function timeStep = step(obj)
            timeStep = diff(obj.sampling);
            temp = unique(timeStep);
            if length(temp) == 1
                timeStep = temp;
            end
        end
        function boolean = isUniform(obj)
            boolean = (length(obj.step())==1);
        end
        function index = subsindex(obj)
            index = find(obj.value == obj.sampling)-1;
        end
    end
end
