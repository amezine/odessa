classdef Array < handle
    % ARRAY Construct an array of heterogeneous objects
    properties
        objects % Cell of objects
    end
    
    properties (Hidden)
        struct_  = NaN
        classes_ = NaN
        class_   = NaN
    end
    
    methods % Constructor
        function obj = Array(varargin)
            if nargin == 0, return; end
            
            switch class(varargin{1})
                case 'struct'
                    structure = varargin{1};
                    dim = structfun(@numel,structure);
                    obj = cell(sum(dim),1);
                    
                    [fields,order] = unique(fieldnames(structure));
                    dim = cumsum(dim(order));
                    dim = [[1;dim(1:end-1)+1] dim];
                    
                    for i = 1:numel(fields)
                        [obj(dim(i,1):dim(i,2))] = structure.(fields{i})(:);
                    end
                    
                    obj = Array(obj);
                otherwise
                    temp = [sum(cellfun('size',varargin,1)) size(varargin{1},2)];
                    obj(temp(1),temp(2)) = Array();
                    obj(1).objects = cell(temp);
                    
                    dim = cumsum(cellfun(@(x) size(x,1),varargin));
                    dim = [[1 dim(1:end-1)+1];dim];
                    for i = 1:nargin
                        obj(1).objects(dim(1,i):dim(2,i),:) = cell(varargin{i});
                    end
            end
        end
        function cellObj = cell(array)
            cellObj = array(1).objects;
        end
        function arrayObj = vertcat(varargin)
            % Compute the size
            dim = [0,size(varargin{1},2)];
            for i = 1:nargin
                dim(1) = dim(1) + size(varargin{i},1);
            end
            % Call constructor
            arrayObj = Array(cell(dim));
            varargin = cellfun(@(x) cell(x),varargin,'UniformOutput',false);
            arrayObj(1).objects = vertcat(varargin{:});
        end
        function arrayObj = horzcat(varargin)
            % Compute the size
            dim = [size(varargin{1},1) 0];
            for i = 1:nargin
                dim(2) = dim(2) + size(varargin{i},2);
            end
            % Call constructor
            arrayObj = Array(cell(dim));
            varargin = cellfun(@(x) x.objects,varargin,'UniformOutput',false);
            arrayObj(1).objects = horzcat(varargin{:});
        end
        function [structObj,classList] = struct(obj)
            % STRUCT Convert an array object in structure
            %
            % Syntax
            %   s = STRUCT(array)
            %   [s,c] = STRUCT(array)
            %
            % Description
            %   s = STRUCT(array) return a structure from an array of heterogenous
            %   class. Each fields of the structure correspond to a name of class
            obj = obj(1);
            if isstruct(obj.struct_)
                structObj = obj.struct_;
            else
                classes = cellfun(@(x) class(x),obj.objects,'UniformOutput',false);
                
                classList = unique(classes);
                
                for i = 1:numel(classList);
                    structObj.(classList{i}) = [obj.objects{ismember(classes,classList{i})}];
                end
                obj.struct_  = structObj;
                obj.classes_ = classList;
            end
        end
        function arrayCopied = copy(array,A,copyCode)
            array = array(1);
            objOriginal = array.objects;
            objCopy = cell(size(objOriginal));
            if nargin == 1
                [objCopy{1},copyCode] = copy(array.objects{1});
                A = objCopy{1};
            else
                objCopy{1} = copy(A,array.objects{1},copyCode);
            end
            
            for i = 2:numel(objCopy)
                objCopy{i} = heterogeneousCopy(objOriginal{i});
            end
            
            arrayCopied = Array(cell(size(array)));
            arrayCopied(1).objects = objCopy;
            
            function B = heterogeneousCopy(B)
                if isa(B,'handle')
                    B = copy(A,B,copyCode);
                end
            end
        end
        function cellstr = num2cellstr(obj)
            obj = obj(1).objects;
            cellstr = cellfun(@(x) x.name,obj,'UniformOutput',false)';
        end
    end
    
    methods % Class Information
        function val = class(obj)
            obj = obj(1);
            if isnan(obj.class_)
                obj.class_ = commonclass(obj);
            end
            val = obj.class_;
        end
        function classNames = classes(obj)
            classNames =  cellfun(@class,obj(1).objects,'UniformOutput',false);
        end
        function meta = metaclass(obj)
            meta = metaclass(obj(1).objects{1});
        end
        function classObj = who(obj,className)
            obj = obj(1).objects;
            classObj = [obj{cellfun(@(x) isa(x,className),obj)}];
        end
        function boolean = isa(obj,className)
            if strcmpi(className,'Array')
                boolean = true;
            else
                boolean = isa(obj(1).objects{1},className);
            end
        end
    end
    
    methods % Array Manipulation
        function transposed = transpose(obj)
            obj = obj(1);
            transposed(size(obj.objects,2),size(obj.objects,1)) = Array;
            transposed(1).objects = transpose(obj.objects);
        end
        function ctransposed = ctranspose(obj)
            obj = obj(1);
            ctransposed(size(obj.objects,2),size(obj.objects,1)) = Array;
            ctransposed(1).objects = ctranspose(obj.objects);
        end
        function boolean = eq(obj1,obj2)
            obj1 = obj1(1).objects;
            obj2 = obj2(1).objects;
            if numel(obj1) ~= numel(obj2)
                switch 1
                    case numel(obj1)
                        obj1 = repmat(obj1,size(obj2));
                    case numel(obj2)
                        obj2 = repmat(obj2,size(obj1));
                    otherwise
                        error('Array:eq','Incompatible dimensions');
                end
            end
            if nargout
                if all(size(obj1) == size(obj2))
                    boolean = arrayfun(@(i) eq(obj1{i},obj2{i}),1:numel(obj1));
                    boolean = reshape(boolean,size(obj1));
                else
                    error('Matrix dimensions must agree.');
                end
            else
                arrayfun(@(i) eq(obj1{i},obj2{i}),1:numel(obj1));
            end
        end
        function obj = sort(obj)
            obj = obj(1);
            [junk,index] = sort(cellfun(@(x) x.name,obj.objects,'UniformOutput',false));%#ok
            obj.objects = obj.objects(index);
        end
        function varargout = subsasgn(obj, s, varargin)
            varargout = {obj};
            obj = obj(1);
            
            switch s.type
                case {'()','{}','.'}
                    index = s.subs{1};
                    if numel(varargin{1}) == numel(index);
                        varargin = cell(varargin{:});
                        [obj.objects{index}] = deal(varargin{:});
                    else
                        [obj.objects{index}] = deal([varargin{:}]);
                    end
                    return
            end
        end
        function varargout = subsref(obj,s)
            
            % Call of methods and proterties of the Array class
            if isequal('objects',s(1).subs) || isamethod(s(1)) || (length(s) > 1 && (isequal('objects',s(2).subs) || isamethod(s(2))))
                switch s(1).type
                    case '()'
                        index = s(1).subs{1};
                        [varargout{1:nargout}] = builtin('subsref',[obj(1).objects{index}],s(2:end));return
                    case '.'
                        if nargout == 0
                            builtin('subsref',obj(1),s);return
                        else
                            [varargout{abs(nargout(['Array/' s(1).subs]))+1:nargout}] = deal([]);
                            [varargout{1:abs(nargout(['Array/' s(1).subs]))}] = builtin('subsref',obj(1),s);return
                        end
                end
            end
            
            obj = obj(1);
            
            if nargout == 0
                switch s(1).type
                    case '()'
                        index = s(1).subs{1};
                        if length(s) == 1
                            [obj.objects{index}]
                        else
                            varargout = cellfun(@(x) builtin('subsref', x,s(2:end)),obj.objects(index),'UniformOutput',false);
                        end
                    otherwise
                        if ischar(s(1).subs) && ismethod(obj.objects{1},s(1).subs)
                            cellfun(@(x) builtin('subsref',x,s),obj.objects)
                        else
                            for i = 1:numel(obj.objects)
                                builtin('subsref',obj.objects{i},s)
                            end
                        end
                end
            else
                switch s(1).type
                    case '()'
                        index = s(1).subs{1};
                        if length(s) == 1
                            varargout{1} = [obj.objects{index}];
                        else
                            varargout{1} = builtin('subsref', obj.objects{index},s(2:end));
                        end
                        return
                    otherwise
                        if nargout == 1
                            varargout{1} = cellfun(@(x) builtin('subsref',x,s),obj.objects,'UniformOutput',false);
                            varargout{1} = varargout{1}{1};
                        else
                            varargout = cellfun(@(x) builtin('subsref',x,s),obj.objects,'UniformOutput',false);
                        end
                        return
                end
            end
            function boolean = isamethod(s)
                boolean = ischar(s.subs) && ismethod(obj,s.subs);
            end
        end
        function boolean = ismember(array1,array2)
            if isa(array1(1),'Entity')
                x1 = cell(numel(array1),1);
                for i = 1:numel(array1)
                    x1(i) = {array1(1).objects{i}.name};
                end
            else
                x1 = array1;
            end
            if isa(array2(1),'Entity')
                x2 = cell(numel(array2),1);
                for i = 1:numel(array2)
                    x2(i) = {array2(1).objects{i}.name};
                end
            else
                x2 = array2;
            end
            boolean = ismember(x1,x2);
        end
        function objFound = find(obj, name)
            obj = obj(1);
            index = ismember(cellfun(@(x) x.name, obj.objects,'UniformOutput',false),name);
            if any(index)
                objFound = [obj.objects{index}];
            end
        end
        function [objUnique,index_unique] = unique(obj)
            classNames = classes(obj);classNames = classNames(:);
            classNamesUnique = unique(classNames);
            
            objUnique = cell(numel(classNames),1);
            Objects = obj(1).objects(:);
            dim = cumsum(cellfun(@(x) sum(strcmp(x,classNames)),classNamesUnique));
            dim = [[1;dim(1:end-1)+1] dim];
            
            for i = 1:length(classNamesUnique)
                [temp,index] = unique([Objects{strcmp(classNamesUnique{i},classNames)}]);
                index1 = dim(i,1):dim(i,2);
                objUnique(index1(index)) = temp;
            end
            
            objUnique(cellfun('isempty',objUnique)) = [];
            if nargout == 2
                index_unique = [];
                for i = 1:numel(objUnique)
                    index_unique = [index_unique;find(cellfun(@(x) eq(x,objUnique{i}),Objects),1,'last')];
                end
            end
            
            objUnique = Array(objUnique);
        end
        function args = getArguments(obj)
            obj = obj(1).objects(:);
            args = cellfun((@(x) getArguments(x)),obj,'UniformOutput',false);
            args = vertcat(args{:});
        end
        function listen(obj,events,action)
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
            structfun(@(s) listen(s,events,action),struct(obj));
        end
    end
    
    methods (Hidden)
        function bool = isnan(obj)
            bool= false; 
        end
        function int = numel(obj)
            int = numel(obj(1).objects);
        end
        function int = length(obj)
            int = length(obj(1).objects);
        end
        function varargout = size(obj, varargin)
            [varargout{1:nargout}] = size(obj(1).objects,varargin{:});
        end
    end
    methods
        function obj = regexpobj(array, varargin)
            % REGEXP Return the object whose name match regular expression
            if nargin == 1 ; help Array.regexpobj ; obj = [] ; return ; end
            obj = array(1);
            obj = obj.objects;
            index = regexp(cellfun(@(x) {x.name},obj),varargin{:});
            obj = [obj{~cellfun('isempty',index)}];
        end
    end
end
