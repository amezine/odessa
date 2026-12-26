classdef Entity < handle & dynamicprops
    % ENTITY Superclass of all class in Odessa.
    %
    % Entity properties:
    %   name        - Name of the Entity object
    %   description - Description of the Entity object
    %
    % Entity methods:
    %   find - Find objects matching specified name
    %   sort - Sort objects alphabetically according to the their names
    %   copy - Make a deep copy of an object.
    
    properties (Dependent)
        name           % Name of the Entity object (char)
        description    % Decription of the Entity object (char)
    end
    
    events
        nameSet
        descriptionSet
        classSet
    end
    
    properties (Hidden)
        name_        = NaN
        description_ = NaN
    end
    
    properties (Transient, Hidden)
        listened
        newObject
        copies = struct;
        copyCode
    end
    
    methods
        function obj = Entity(varargin)
            if nargin == 0 ; return; end
            set_(obj,varargin{:});
        end
        function cell = cellstr(obj)
            cell = {obj.name};
        end
        function found = find(obj,varargin)
            % Find objects matching specified name
            if iscell(varargin{1})
                varargin = varargin{1};
            end
            obj = unique(obj);
            found = eval(class(obj));
            found(1) = [];
            for i = 1:length(varargin)
                found = [found;obj.findobj('name',varargin{i})];
            end
            
            found(cellfun('isempty',{found.name})) = [];
        end
        function arrayObj = horzcat(varargin)
            % Horizontal concatenation
            varargin = varargin(~cellfun('isempty',varargin));
            isSameClass = cellfun('isclass',varargin,class(varargin{1}));
            if all(isSameClass)
                % Homogeneous Concatenation
                arrayObj = cat(2,varargin{:});
            elseif sum(~isSameClass) == 1 && iscellstr(varargin(isSameClass))
                varargin{~isSameClass} = varargin{~isSameClass}.name;
                arrayObj = horzcat(varargin{:});
            else
                % Heterogenous Concatenation
                varargin = cellfun(@(x) transpose(x),varargin,'UniformOutput',false);
                arrayObj = Array(varargin{:}).';
            end
        end
        function arrayObj = vertcat(varargin)
            % Vertical concatenation
            varargin = varargin(~cellfun('isempty',varargin));
            isSameClass = cellfun('isclass',varargin,class(varargin{1}));
            if all(isSameClass)
                % Homogeneous Concatenation
                arrayObj = cat(1,varargin{:});
            elseif sum(~isSameClass) == 1 && iscellstr(varargin(isSameClass))
                varargin{~isSameClass} = varargin{~isSameClass}.name;
                arrayObj = horzcat(varargin{:});
            else
                % Heterogenous Concatenation
                arrayObj = Array(varargin{:});
            end
        end
        function structObj = structure(obj)
            warning off MATLAB:structOnObject
            structObj = builtin('struct',obj);
            warning on MATLAB:structOnObject
        end
        function structObj = struct(obj)
            structObj.(class(obj)) = obj;
        end
        function classObj = who(obj,className)
            % Return all objects of class a specific class
            if strcmpi(className,class(obj))
                classObj = obj;
            else
                classObj = [];
            end
        end
        function newObj = cast(obj,class)
            if ischar(class)
                class = str2func(class);
            end
            newObj = class(obj);
            obj.newObject = newObj;
            notify(obj,'classSet');
        end
        function cellObj = cell(obj)
            % CELL Convert an array of Entity objects into a cell of Entity objects
            %
            % Syntax
            %   B = cell(A)
            %
            % Input Argument
            %   A | Entity | Array of Entity objects
            %
            % Output Argument
            %   B | Cell   | Cell of Entity objects
            %
            % Example
            %   % number of rows
            %   r = 5;
            %
            %   % number of lines
            %   l = 3;
            %
            %   % creation of an array of Parameter objects
            %   A = Quantity('A',r,l);
            %
            %   % conversion form array to cell
            %   B = cell(A);
            %
            % See Also
            %   cell
            cellObj = mat2cell(obj,ones(size(obj,1),1),ones(size(obj,2),1)); %#ok
        end
        function obj = array(obj) ; end
        function obj  = objects(obj) ; obj = {obj}  ; end
        function varargout = colon(obj,varargin)
            if iscellstr(varargin)
                if ~isempty(strfind(varargin{1},'%'))
                    varargin = regexprep(varargin,'%','');
                    [varargout{1:nargout}] = obj.set('description',varargin{:});
                else
                    [varargout{1:nargout}] = obj.set('name',varargin{:});
                end
            end
        end
    end
    
    methods % Setter Getter
        function varargout = describe(obj,description)
            % Set description for an array of Entity
            [varargout{1:nargout}] = set(obj,'description',description);
        end
        function varargout = set(obj,varargin)
            % SET Modify property value of an Entity object
            %
            % Syntax
            %   SET(obj,'PropertyName1',PropertyValue1,...,'PropertyNameN',PropertyValueN)
            %   newObj = SET(obj,...)
            %
            % Description
            %   SET(obj,'PropertyName1',PropertyValue1,...,'PropertyNameN',PropertyValueN)
            %   modify the property of the Entity obj. ''PropertyName' must be an
            %   have a public set access. set() methods also send a notification. If
            %   events is defined
            %
            %   newObj = SET(obj,...) apply the change on a copy of obj, but doesn't
            %   modify the properties of obj.
            
            if nargout ; obj = copy(obj); varargout{1} = obj; end
            
            evts = set_(obj,varargin{:});
            
            if nargout ; return ; end
            
            for i = 1:numel(obj)
                notification(obj(i),evts{:});
            end
            
        end
        function evts = set_(obj,varargin)
            % SET_ Modify property value of an Entity object
            %   contrary the set methods, no event is produce.
            %
            % Syntax
            %   SET_(obj,'PropertyName1',PropertyValue1,...,'PropertyNameN',PropertyValueN)
            %   newObj = SET_(obj,...)
            %
            % Description
            %   SET_(obj,'PropertyName1',PropertyValue1,...,'PropertyNameN',PropertyValueN)
            %   modify the property of the Entity obj. ''PropertyName' must be an
            %   have a public set access. Contrary to set(), set_() method
            %   didn't send any notification.
            %
            %   newObj = SET_(obj,...) apply the change on a copy of obj, but doesn't
            %   modify the properties of obj.
            
            if nargin == 1 ; evts = {} ; return ;end
            evts = strcat(varargin(1:2:end),'Set');
            [evts,index] = intersect(evts, events(obj));
            index = 2*index-1;
            varargin(index) = strcat(varargin(index),'_');
            
            dobj = ndims(obj); % Get the number of dimension
            nobj = numel(obj); % Get the number of element
            sobj = size(obj);  % Get the size of the object
            
            for i = 1:2:nargin-1
                prop = varargin{i};
                val = varargin{i+1};
                
                if ischar(val)
                    val = {val};
                end
                
                [sval{1:dobj}] = size(val);
                if (any(sobj ~= [sval{:}]))
                    switch numel(val)
                        case 0
                            [obj.(prop)] = deal([])      ;continue
                        case 1
                            if iscell(val); val = val{1} ; end
                            [obj.(prop)] = deal(val)     ; continue
                        case nobj
                            
                        otherwise
                            [obj.(prop)] = deal(val)     ;continue
                    end
                end
                
                switch class(val)
                    case 'cell'
                        [obj.(prop)] = deal(val{:});
                    case 'function_handle'
                        [obj.(prop)] = deal(val);
                    otherwise
                        for j = 1:nobj
                            obj(j).(prop) = val(j);
                        end
                end
            end
        end
        
        function set.description(obj,val)  ; obj.description_ = val   ; notify(obj, 'descriptionSet') ; end
        function set.description_(obj,val) ; obj.description_ = val   ; end
        function val = get.description(obj); val = getDescription(obj); end
        function val = getDescription(obj)
            if isnan(obj.description_)
                setDefaultDescription(obj);
            end
            val = obj.description_;
        end
        
        function set.name(obj,val)         ; obj.name_ = val          ; notify(obj, 'nameSet')        ; end
        function set.name_(obj,val)        ; obj.name_ = obj.setName_(val)                           ; end
        function val = get.name(obj)       ; val = getName(obj)       ; end
        function val = getName(obj)
            if isnan(obj.name_)
                setDefaultName(obj);
            end
            val = obj.name_;
        end
        
    end
    
    methods (Hidden) % Overloadable Setter Getter
        function setDefaultDescription(obj) ; obj.description_ = ''  ; end
        function setDefaultName(obj)        ; obj.name_        = ''  ; end
        function val = setName_(obj,val)                             ; end %#ok
        function val = getDependencies(obj) ; val = []               ; end %#ok
    end
    
    methods
        function [obj,index] = regexpobj(obj,varargin)
            % REGEXP Return the object whose name match regular expression
            obj = unique(obj);
            index = regexp({obj.name},varargin{:});
            index = ~cellfun('isempty',index);
            obj = obj(index);
        end
    end
    
    methods (Hidden) % String Operation
        function boolean = strcmp(obj1,obj2)
            % STRCMP Compare name of two entities
            boolean = strcmp(num2str(obj1),num2str(obj2));
        end
        function boolean = strcmpi(obj1,obj2)
            % STRCMP Compare name of two entities ignoring case
            boolean = strcmpi(num2str(obj1),num2str(obj2));
        end
        function boolean = strncmpi(obj1,obj2,n)
            % STRNCMPI Compare first n characters of entities ignoring case
            boolean = strncmpi(num2str(obj1),num2str(obj2),n);
        end
        function boolean = strncmp(obj1,obj2,n)
            % STRNCMP Compare first n characters of entities
            boolean = strncmp(num2str(obj1),num2str(obj2),n);
        end
        function k = strfind(obj,pattern)
            % STRFIND Find one string within entity name
            k = strfind(cellstr(obj),pattern);
        end
        function varargout = regexp(obj,varargin)
            % REGEXP Match regular expression
            [varargout{1:nargout}] = regexp({obj.name},varargin{:});
        end
        function varargout = regexpi(obj,varargin)
            % REGEXPI Match regular expression ignoring case
            [varargout{1:nargout}] = regexpi({obj.name},varargin{:});
        end
        function varargout = regexprep(obj,varargin)
            % REGEXPREP Replace string using regular expression
            [varargout{1:nargout}] = regexprep(obj.name,varargin{:});
        end
        function str = num2str(q)
            if numel(q) > 1
                str = reshape({q.name},size(q,1),size(q,2));
            else
                str = q.name;
            end
        end
    end
    
    methods (Hidden) % Logical Operation
        function bool = isnan(obj) ; bool = false             ; end %#ok
        function bool = le(e1, e2) ; bool = le@handle(e1, e2) ; end
        function bool = lt(e1, e2) ; bool = lt@handle(e1, e2) ; end
        function bool = ne(e1, e2) ; bool = ne@handle(e1, e2) ; end
        function bool = ge(e1, e2) ; bool = ge@handle(e1, e2) ; end
        function bool = gt(e1, e2) ; bool = gt@handle(e1, e2) ; end
    end
    
    methods (Hidden) % Handle Operation
        function varargout = listen(obj,events,action)
            % LISTEN Add listener to a Entity object
            %
            % Syntax
            %   entity.listen(eventName,callback)
            %
            % Input Argument
            %   entity | Entity   | Entity object
            %   event  | Cellstr  | Cell of events names
            %
            % See Also
            %   addlistener
            
            if nargin == 1 ; help Entity.listen ; return ; end
            
            if iscell(events)
                n_evt = numel(events);
                h = cell(numel(events),1);
                switch n_evt
                    case 1
                        for i = 1:n_evt
                            h{i} = addlistener(obj,events{1},action);
                        end
                    case numel(action)
                        for i = 1:n_evt
                            h{i} = addlistener(obj,events{i},action(i));
                        end
                    otherwise
                        for i = 1:n_evt
                            h{i} = addlistener(obj,events{i},action);
                        end
                end
            else
                h = addlistener(obj,events,action);
            end
            if nargout
                varargout{1} = h;
            end
        end
        function varargout = listenprop(obj,prop,action)
            varargout{1:nargout} = obj.listen(strcat(prop,'Set'),action);
        end
        function notification(obj,varargin)
            for i = 1:nargin-1
                notify(obj,varargin{i});
            end
        end
        function varargout = classify(obj,varargin)
            varargout = cell(1,nargout);
            for i = 1:nargout
                if isa(obj,varargin{i})
                    varargout{i} = sort(obj(:));
                else
                    varargout{i} = [];
                end
            end
        end
        function val = classes(obj)
            val = {class(obj)};
        end
    end
    
    methods (Hidden, Static)
        function varargout = collection(varargin)
            persistent collector
            if nargout == 1
                if isempty(collector)
                    varargout{1} = [];
                else
                    index = cellfun(@(x) {isvalid(x)},collector);
                    collector = cellfun(@(c,i) {c(i)},collector,index);
                    collector(cellfun('isempty',collector)) = [];
                    varargout{1} = collector;
                end
                return
            end
            if nargin == 1
                if isempty(collector)
                    collector = varargin;
                end
                collector = [collector;varargin];
            end
        end
    end
end
