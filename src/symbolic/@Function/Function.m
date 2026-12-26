classdef Function < Expression
    
    properties
        argin = NaN  % Input Argument of the Function object
    end
    
    properties (Dependent)
        nargin % Number of Input Argument
    end
    
    properties (Hidden)
        obsolete = true
        argin_   = NaN
        nargin_  = NaN
    end
    
    events
        arginSet
    end
    
    methods % Constructor
        function obj = Function(arg_one,varargin)
            % Function Constructor of Function object
            %
            % Syntax
            %   f = Function()
            %   f = Function(body, ...)
            %
            % Examples
            %   parameters a b
            %   f = a + b;
            %
            %   Function a+b
            
            % Default constructor
            if nargin == 0 ; return ; end
            
            constructor = str2func(class(obj));
            if ischar(arg_one)
                nstr = numel(strfind(arg_one,'%s'));
                if nstr > 0
                    Argin = varargin(1:nstr);
                    varargin = varargin(nstr+1:end);
                    argNames = cellfun(@num2cellstr,Argin,'UniformOutput',false);
                    dim = [cellfun('size',Argin,1);cellfun('size',Argin,2)];
                    if max(dim(:)) > 1
                        s = max(dim,[],2);
                        obj(s(1),s(2)) = constructor();
                    end
                    if  dim(:,1) == dim(:,end)
                        Argin = arrayfun(@(varargin) varargin,Argin{:},'UniformOutput',false);
                        formula = cellfun(@(varargin) sprintf(arg_one,varargin{:}),argNames{:},'UniformOutput',false);
                    elseif numel(Argin{2}) == 1
                        Argin = arrayfun(@(varargin) [varargin Argin{2}],Argin{1},'UniformOutput',false);
                        formula = cellfun(@(varargin) sprintf(arg_one,varargin{:},argNames{2}{1}),argNames{1},'UniformOutput',false);
                    else
                        Argin = arrayfun(@(varargin) [Argin{1} varargin],Argin{2},'UniformOutput',false);
                        formula = cellfun(@(varargin) sprintf(arg_one,argNames{1}{1},varargin{:}),argNames{2},'UniformOutput',false);
                    end
                    [obj.formula_] = deal(formula{:});
                    [obj.format_ ] = deal(arg_one);
                    [obj.argin_  ] = deal(Argin{:});
                else
                    varname = symvar(strcat(arg_one));
                    variables(varname{:});
                    varname = Function(eval(strcat(arg_one)));
                    obj.formula_ = varname.formula;
                    obj.argin_ = varname.getArgin;
                    delete(varname);
                end
            elseif isconstant(arg_one)
                obj.formula_ = num2str(arg_one);
            elseif isa(arg_one,'Quantity')
                obj = constructor('%s',arg_one);
            elseif isa(arg_one,'Function')
                obj.name_        = arg_one.name;
                obj.formula_     = arg_one.formula;
                if isempty(arg_one.getArgin)
                    obj.argin_       = {};
                else
                    obj.argin_       = arg_one.getArgin;
                end
                obj.description_ = arg_one.description;
            else
                error('Odessa:Quantity','Invalid Argument Type');
            end
            set(obj,varargin{:});
        end
    end
    
    methods % Setter Getter
        function val = get.argin(obj)
            if obj.obsolete
                if iscell(obj.argin_) && ~isempty(obj.argin_)
                    val = unique(vertcat(obj.argin_{~cellfun(@isnan,obj.argin_)}));
                    obj.argin_ = cell(val);
                else
                    val = obj.argin_;
                end
                obj.obsolete = false;
                obj.nargin_ = numel(val);
                obj.argin = val; return
            end
            val = obj.argin;
        end
        function val = get.nargin(obj)
            val = obj.getNargin;
        end
        
        function set.argin(obj,val) ; obj.argin = val; end
        function set.argin_(obj,val)
            obj.obsolete = true;
            if ~iscell(val)
                obj.argin_ = {};return
            end
            ind = 1:numel(val);
            for i = ind
                if isa(val{i},'Expression')
                    val{i} = getArgin(val{i});
                else
                    ind(i) = 0;
                    val{i} = {};
                end
            end
            obj.argin_ = cat(1,val{nonzeros(ind)});
        end
    end
    
    methods (Hidden)
        function val = getNargin(obj)
            if obj.obsolete
                setDefaultNargin(obj)
            end
            val = obj.nargin_;
        end
        function setDefaultNargin(obj) ; obj.nargin_ = numel(obj.argin) ; end
    end
    
    methods
        function updateName(obj,src,evtData)
            temp = obj;
            line = '';
            
            fields = fieldnames(obj.argin);
            for i = 1:length(fields)
                args.(fields{i}) = obj.argin.(fields{i});
                for j = 1:length(args.(fields{i}))
                    if src == args.(fields{i})(j)
                        line = sprintf('%s%s = args.(fields{%d})(%d);\n',line,src.oldFormula,i,j);
                    else
                        line = sprintf('%s%s = args.(fields{%d})(%d);\n',line,args.(fields{i})(j).formula,i,j);
                    end
                end
            end
            
            line = sprintf(['%stemp = ' obj.formula ';'],line);
            
            eval(line);
            obj.formula_ = temp.formula_;
        end
        function replaceArgument(obj,src,evtData)
            index = arrayfun(@(x) isequal(x,src),obj.argin);
            newObject = src.newObject;
            obj.argin_(index) = newObject;
        end
        function args = getArgin(obj)
            args = [obj.argin_];
        end
        function args = getArgin_(obj)
            args = {obj.argin_};
        end
        function boolean = isConstant(obj)
            boolean = isempty(obj.argin_);
        end
    end
    
end
