classdef Expression < Entity
    % EXPRESSION Class that represents symbolical expression
    properties (Dependent)
        formula     % Mathematical formulation of the symbolic expression
    end
    
    properties (Hidden)
        format_  = '%s'
        formula_ = NaN
    end
    
    properties (Dependent,Hidden)
        lastop % Last Operation Applied to the Expression
    end
    
    properties (Transient,Hidden)
        table_
    end
    
    events
        formulaSet % Modification of formula
    end
    
    properties (Hidden, Transient)
        oldFormula % Save the old formulation
    end
    
    methods % Constructor
        function obj = Expression(format,varargin)
            if nargin == 0 ; return ; end
            nstr = numel(strfind(format,'%s'));
            if nstr > 0
                argin = varargin(1:nstr);
                varargin = varargin(nstr+1:end);
                obj.format_  = format;
                argnames     = cellfun(@(x) {num2str(x)},argin);
                obj.formula_ = sprintf(format,argnames{:});
            end
            set_(obj,varargin{:});
        end
    end
    
    methods
        function varargout = eval(obj,varargin)
            % eval eval the function with new set of argument
            % the mathematical formula of the quantity
            
            while any(cellfun(@iscell,varargin))
                varargin = varargin{:};
            end
            line = '';
            
            args = obj.argin;
            for i = 1:nargin-1
                if ischar(varargin{i})
                    line = sprintf('%s%s = %s(varargin{%d});',line,args(i),class(args(i)),k);
                else
                    line = sprintf('%s%s = (varargin{%d});',line,args(i).name,i);
                end
            end
            
            line = sprintf(['%s varargout = {' obj.formula '};'],line);
            eval(line);
        end
        function cObj = toC(obj)
            
            cObj(numel(obj)) = C();
            for i = 1:numel(obj)
                var = symvar(obj(i));
                eval(['cquantities' sprintf(' %s',var{:})]);
                cObj(i) = eval(obj.name);
            end
            cObj = reshape(cObj,size(obj));
            
        end
        function texObj = toTex(obj)
            if isa(obj,'Latex') ; texObj = obj; return ; end
            texObj(numel(obj)) = Latex();
            for i = 1:numel(obj)
                var = symvar(obj(i));
                eval(['latex' sprintf(' %s',var{:})]);
                texObj(i) = eval(obj(i).formula_);
            end
            texObj = reshape(texObj,size(obj));
        end
    end
    
    methods % Getter Setter
        function reformulate(obj,val)        ; set(obj,'oldFormula',{obj.formula},'formula',val)     ; end
        function set.formula(obj,val)        ; obj.formula = val     ; notify(obj,'formulaSet')      ; end
        function val = get.lastop(obj)       ; val = regexprep(obj.format_,{'[()]','%s',' '},'')     ; end
        function val = get.formula(obj)      ; val = obj.formula_                                    ; end
    end
    
    methods (Hidden) % Mathematical Operations
        % Trigonometric
        function varargout = acos(obj)       ; [varargout{1:nargout}] = quantify('acos(%s)' ,obj)          ; end
        function varargout = acosd(obj)      ; [varargout{1:nargout}] = quantify('acosd(%s)',obj)          ; end
        function varargout = acosh(obj)      ; [varargout{1:nargout}] = quantify('acosh(%s)',obj)          ; end
        function varargout = acot(obj)       ; [varargout{1:nargout}] = quantify('acot(%s)' ,obj)          ; end
        function varargout = acotd(obj)      ; [varargout{1:nargout}] = quantify('acotd(%s)',obj)          ; end
        function varargout = acoth(obj)      ; [varargout{1:nargout}] = quantify('acoth(%s)',obj)          ; end
        function varargout = acsc(obj)       ; [varargout{1:nargout}] = quantify('acsc(%s)' ,obj)          ; end
        function varargout = acscd(obj)      ; [varargout{1:nargout}] = quantify('acscd(%s)',obj)          ; end
        function varargout = acsch(obj)      ; [varargout{1:nargout}] = quantify('acsch(%s)',obj)          ; end
        function varargout = asec(obj)       ; [varargout{1:nargout}] = quantify('asec(%s)' ,obj)          ; end
        function varargout = asecd(obj)      ; [varargout{1:nargout}] = quantify('asecd(%s)',obj)          ; end
        function varargout = asech(obj)      ; [varargout{1:nargout}] = quantify('asech(%s)',obj)          ; end
        function varargout = asin(obj)       ; [varargout{1:nargout}] = quantify('asin(%s)' ,obj)          ; end
        function varargout = asind(obj)      ; [varargout{1:nargout}] = quantify('asind(%s)',obj)          ; end
        function varargout = asinh(obj)      ; [varargout{1:nargout}] = quantify('asinh(%s)',obj)          ; end
        function varargout = atan(obj)       ; [varargout{1:nargout}] = quantify('atan(%s)' ,obj)          ; end
        function varargout = atan2(obj)      ; [varargout{1:nargout}] = quantify('atan2(%s)',obj)          ; end
        function varargout = atand(obj)      ; [varargout{1:nargout}] = quantify('atand(%s)',obj)          ; end
        function varargout = atanh(obj)      ; [varargout{1:nargout}] = quantify('atanh(%s)',obj)          ; end
        function varargout = cos(obj)        ; [varargout{1:nargout}] = quantify('cos(%s)'  ,obj)          ; end
        function varargout = cosh(obj)       ; [varargout{1:nargout}] = quantify('cosh(%s)' ,obj)          ; end
        function varargout = cosd(obj)       ; [varargout{1:nargout}] = quantify('cosd(%s)' ,obj)          ; end
        function varargout = cot(obj)        ; [varargout{1:nargout}] = quantify('cot(%s)'  ,obj)          ; end
        function varargout = coth(obj)       ; [varargout{1:nargout}] = quantify('coth(%s)' ,obj)          ; end
        function varargout = cotd(obj)       ; [varargout{1:nargout}] = quantify('cotd(%s)' ,obj)          ; end
        function varargout = csc(obj)        ; [varargout{1:nargout}] = quantify('csc(%s)'  ,obj)          ; end
        function varargout = csch(obj)       ; [varargout{1:nargout}] = quantify('csch(%s)' ,obj)          ; end
        function varargout = cscd(obj)       ; [varargout{1:nargout}] = quantify('cscd(%s)' ,obj)          ; end
        function varargout = hypot(obj)      ; [varargout{1:nargout}] = quantify('hypot(%s)',obj)          ; end
        function varargout = sec(obj)        ; [varargout{1:nargout}] = quantify('sec(%s)'  ,obj)          ; end
        function varargout = secd(obj)       ; [varargout{1:nargout}] = quantify('secd(%s)' ,obj)          ; end
        function varargout = sech(obj)       ; [varargout{1:nargout}] = quantify('sech(%s)' ,obj)          ; end
        function varargout = sin(obj)        ; [varargout{1:nargout}] = quantify('sin(%s)'  ,obj)          ; end
        function varargout = sind(obj)       ; [varargout{1:nargout}] = quantify('sind(%s)' ,obj)          ; end
        function varargout = sinh(obj)       ; [varargout{1:nargout}] = quantify('sinh(%s)' ,obj)          ; end
        function varargout = tan(obj)        ; [varargout{1:nargout}] = quantify('tan(%s)'  ,obj)          ; end
        function varargout = tand(obj)       ; [varargout{1:nargout}] = quantify('tand(%s)' ,obj)          ; end
        function varargout = tanh(obj)       ; [varargout{1:nargout}] = quantify('tanh(%s)' ,obj)          ; end
        
        % Exponential
        function varargout = exp(obj)        ; [varargout{1:nargout}] = quantify('exp(%s)'  ,obj)          ; end
        function varargout = log(obj)        ; [varargout{1:nargout}] = quantify('log(%s)'  ,obj)          ; end
        function varargout = log10(obj)      ; [varargout{1:nargout}] = quantify('log10(%s)',obj)          ; end
        function varargout = sqrt(obj)       ; [varargout{1:nargout}] = quantify('sqrt(%s)' ,obj)          ; end
        function varargout = nthroot(obj,n)  ; [varargout{1:nargout}] = quantify('nthroot(%s,%s)',obj,n)   ; end
        
        % Complex
        function varargout = abs(obj)        ; [varargout{1:nargout}] = quantify('abs(%s)'  ,obj)          ; end
        function varargout = sign(obj)       ; [varargout{1:nargout}] = quantify('sign(%s)' ,obj)          ; end
        
        % Rounding and Remainder
        function varargout = ceil(obj)       ; [varargout{1:nargout}] = quantify('ceil(%s)'  ,obj)         ; end
        function varargout = fix(obj)        ; [varargout{1:nargout}] = quantify('fix(%s)'   ,obj)         ; end
        function varargout = floor(obj)      ; [varargout{1:nargout}] = quantify('floor(%s)' ,obj)         ; end
        function varargout = mod(obj1,obj2)  ; [varargout{1:nargout}] = quantify('mod(%s,%s)',obj1,obj2)   ; end
        function varargout = rem(obj1,obj2)  ; [varargout{1:nargout}] = quantify('rem(%s,%s)',obj1,obj2)   ; end
        function varargout = round(obj)      ; [varargout{1:nargout}] = quantify('round(%s)' ,obj)         ; end
        
        function varargout = diff(varargin)    ; [varargout{1:nargout}] = quantify('diff(%s)' ,varargin{:})   ; end
        function varargout = uplus(obj)        ; [varargout{1:nargout}] = quantify('%s'       ,obj)           ; end
        function varargout = intPow(obj1,obj2) ; [varargout{1:nargout}] = quantify('intPow(%s,%s)',obj1,obj2) ; end
        
        % Logical Operator
        function varargout = ge(obj1,obj2)     ; [varargout{1:nargout}] = quantify('%s >= %s'    ,obj1,obj2)  ; end
        function varargout = le(obj1,obj2)     ; [varargout{1:nargout}] = quantify('%s <= %s'    ,obj1,obj2)  ; end
        function varargout = gt(obj1,obj2)     ; [varargout{1:nargout}] = quantify('%s > %s'     ,obj1,obj2)  ; end
        function varargout = lt(obj1,obj2)     ; [varargout{1:nargout}] = quantify('%s < %s'     ,obj1,obj2)  ; end
        function varargout = Max(obj1,obj2)    ; [varargout{1:nargout}] = quantify('Max(%s, %s)',obj1,obj2)   ; end
        function varargout = Min(obj1,obj2)    ; [varargout{1:nargout}] = quantify('Min(%s, %s)',obj1,obj2)   ; end
        
        % Array Operations
        function result = sum(varargin)
            result = Constant(0);
            if nargin == 1
                for i = 1:numel(varargin{1})
                    result = result + varargin{1}(i);
                end
            else
                for i = 1:nargin
                    result = result + varargin{i};
                end
            end
        end
        function result = prod(varargin)
            result = 1;
            if nargin == 1
                for i = 1:numel(varargin{1})
                    result = result * varargin{1}(i);
                end
            else
                for i = 1:nargin
                    result = result * varargin{i};
                end
            end
        end
        function varargout = Prod(obj)         ; [varargout{1:nargout}] = quantify('prod(%s)' ,obj)        ; end
        function varargout = Sum(obj)          ; [varargout{1:nargout}] = quantify('sum(%s)'  ,obj)        ; end
        
        % Arithmetic Operators
        function varargout = plus(obj1,obj2)
            if isnull(obj1)
                [varargout{1:nargout}] = simplify(obj1,obj2) ; return;
            elseif isnull(obj2)
                [varargout{1:nargout}] = simplify(obj1,obj1) ; return;
            end
            if numel(obj2) == 1 && isa(obj2,'Expression') && strcmp(obj2.formula(1),'-')
                [varargout{1:nargout}] = obj1 - uminus(obj2);
                return;
            end
            [varargout{1:nargout}] = quantify('%s + %s',obj1,obj2);
        end
        function varargout = minus(obj1,obj2)
            if isnull(obj1)      ; [varargout{1:nargout}] = uminus(obj2)               ; return ; end
            if isnull(obj2)      ; [varargout{1:nargout}] = simplify(obj1,obj1)        ; return ; end
            if strcmp(obj1,obj2) ; [varargout{1:nargout}] = simplify(obj1,0)           ; return ; end
            if numel(obj2) == 1 && isa(obj2,'Expression') && strcmp(obj2.formula(1),'-')
                [varargout{1:nargout}] = obj1 + uminus(obj2);
                return ;
            end
            str = parenthesis(obj2,'-','+');
            [varargout{1:nargout}] = quantify(['%s - ' str],obj1,obj2);
        end
        function varargout = mpower(obj1,obj2)
            str1 = parenthesis(obj1,'-','+','/','\','*');
            str2 = parenthesis(obj2,'-','+','/','\','*');
            [varargout{1:nargout}] = quantify([str1 '^' str2],obj1,obj2);
        end
        function varargout = power(obj1,obj2)
            str1 = parenthesis(obj1,'-','+','/','\','*');
            str2 = parenthesis(obj2,'-','+','/','\','*');
            [varargout{1:nargout}] = quantify([str1 '.^' str2],obj1,obj2);
        end
        function varargout = mrdivide(obj1,obj2)
            if isconstant(obj1) || isconstant(obj2)
                if isnull(obj1)
                    [varargout{1:nargout}] = simplify(obj1,0); return;
                elseif isone(obj2)
                    [varargout{1:nargout}] = simplify(obj1,obj1) ; return;
                elseif isequal(obj2, -1)
                    [varargout{1:nargout}] = uminus(obj1);return;
                end
            end
            str1 = parenthesis(obj1,'-','+');
            str2 = parenthesis(obj2,'-','+','/','\','*');
            [varargout{1:nargout}] = quantify([str1 ' / ' str2],obj1,obj2);
        end
        function varargout = rdivide(obj1,obj2)
            if isconstant(obj1) || isconstant(obj2)
                if isnull(obj1)
                    [varargout{1:nargout}] = simplify(obj1,0); return;
                elseif isone(obj2)
                    [varargout{1:nargout}] = simplify(obj1,obj1) ; return;
                elseif isequal(obj2, -1)
                    [varargout{1:nargout}] = uminus(obj1);return;
                end
            end
            str1 = parenthesis(obj1,'-','+');
            str2 = parenthesis(obj2,'-','+','/','\','*');
            [varargout{1:nargout}] = quantify([str1 './' str2],obj1,obj2);
        end
        function varargout = mldivide(obj1,obj2)
            [varargout{1:nargout}] = quantify(['(' str1 ' \ ' str2 ')'],obj1,obj2);
        end
        function varargout = times(obj1,obj2)
            if isconstant(obj2) || isconstant(obj1)
                if isnull(obj1) || isnull(obj2)
                    [varargout{1:nargout}] = obj1 ; return
                elseif isone(obj1)
                    [varargout{1:nargout}] = simplify(obj1,obj2) ; return;
                elseif isone(obj2)
                    [varargout{1:nargout}] = simplify(obj1,obj1) ; return;
                elseif isminus(obj1)
                    [varargout{1:nargout}] = uminus(obj2)  ; return
                elseif isminus(obj2)
                    [varargout{1:nargout}] = uminus(obj1)  ; return
                elseif isconstant(obj2) && isconstant(obj1)
                    [varargout{1:nargout}] = simplify(obj1,double(obj1)^double(obj2)); return
                end
            end
            str1 = parenthesis(obj1,'-','+');
            str2 = parenthesis(obj2,'-','+','\','\');
            [varargout{1:nargout}] = quantify([str1 '.*' str2],obj1,obj2);
        end
        function varargout = mtimes(obj1,obj2)
            if isconstant(obj1) || isconstant(obj2)
                if isnull(obj1) || isnull(obj2)
                    [varargout{1:nargout}] = simplify(obj1,0) ; return;
                elseif isone(obj1)
                    [varargout{1:nargout}] = simplify(obj1,obj2) ; return;
                elseif isone(obj2)
                    [varargout{1:nargout}] = simplify(obj1,obj1) ; return;
                elseif isminus(obj1)
                    [varargout{1:nargout}] = uminus(obj2)  ; return
                elseif isminus(obj2)
                    [varargout{1:nargout}] = uminus(obj1)  ; return
                end
            end
            str1 = parenthesis(obj1,'-','+');
            str2 = parenthesis(obj2,'-','+','\','\');
            [varargout{1:nargout}] = quantify([str1 ' * ' str2],obj1,obj2);
        end
        function varargout = uminus(obj)
            str = parenthesis(obj,'-','+');
            [varargout{1:nargout}] = quantify(['-' str],obj);
            if nargout == 1 ; obj = varargout{1}; end
            set_(obj,'format_','uminus(%s)','formula_',regexprep(obj,{'^--','+\s*-','-\s*-'},{'','-','+'}));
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
            k = strfind(num2cellstr(obj),pattern);
        end
        function index = findexp(obj,varargin)
            index = find(~cellfun('isempty',regexp(obj,varargin{:})));
        end
        function varargout = regexp(obj,varargin)
            % REGEXP Match regular expression
            [varargout{1:nargout}] = regexp({obj.formula},varargin{:});
        end
        function varargout = regexpi(obj,varargin)
            % REGEXPI Match regular expression ignoring case
            [varargout{1:nargout}] = regexpi({obj.formula},varargin{:});
        end
        function varargout = regexprep(obj,varargin)
            % REGEXPREP Replace string using regular expression
            [varargout{1:nargout}] = regexprep({obj.formula},varargin{:});
        end
        function string  = num2str(obj)     ; string  = obj.formula    ; end
        function cellstr = num2cellstr(obj) ; cellstr = {obj.formula}' ; end
    end
    
    methods(Hidden)
        function boolean = isConstant(obj)  ; boolean = false          ; end
        function classNames = classes(obj)
            classNames = repmat({class(obj)},size(obj));
        end
        function obj  = getArgin(obj)  ; obj = {obj}  ; end
        function obj  = getArgin_(obj) ; obj = {obj}  ; end
    end
    
    methods(Static)
        function adj = dependancy(obj)
            obj = obj(1:end);
            N = numel(obj);
            adj = false(N);
            for i = 1:N
                n_i = obj([1:i-1 i+1:N]);
                if isa(obj(i),'Function')
                    adj(i,[1:i-1 i+1:N]) = adj(i,[1:i-1 i+1:N]) | ismember({n_i.formula},array(obj(i).argin));
                elseif isa(obj(i),'State') && ~isempty(obj(i).equation)
                    adj(i,[1:i-1 i+1:N]) = adj(i,[1:i-1 i+1:N]) | ismember({n_i.formula},array(obj(i).equation.argin));
                elseif isa(obj(i),'Reaction')
                    adj(i,[1:i-1 i+1:N]) = adj(i,[1:i-1 i+1:N]) | ismember({n_i.formula},array(obj(i).reaction.argin));
                end
            end
            adj = adj';
            
            function varargout = array(varargin)
                if isa(varargin{1}, 'Entity')
                    varargout{1} = Array(varargin{:});
                else
                    varargout{1} = varargin{1};
                end
            end
        end
    end
end
