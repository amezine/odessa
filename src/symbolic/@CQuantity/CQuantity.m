classdef CQuantity < Expression
    
    properties
        dimension = 0
    end
    
    properties (Hidden,Dependent)        
        dimension_
    end
    
    properties (Hidden)
        lastop_
    end
    
    events
        dimensionSet
    end
    
    methods % Constructor
        function obj = CQuantity(arg_one,varargin)
            if nargin == 0, return; end
            
            switch class(arg_one)
                case 'char'
                    nstr = numel(strfind(arg_one,'%s'));
                    if nstr > 0 % Formated CQuantity
                        Argin = varargin(1:nstr);
                        varargin = varargin(nstr+1:end);
                        argNames = cellfun(@num2str,Argin,'UniformOutput',false);
                        obj.formula_ = sprintf(arg_one,argNames{:});
                        set_(obj,varargin{:});return
                    end
                    switch nargin
                        case 1
                            obj.formula_ = arg_one; return
                        otherwise
                            if ~ischar(arg_one)
                                constructor = str2func(class(obj));
                                arg_two = varargin{1};varargin(1) = [];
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
                            else
                                obj.formula_ = arg_one;
                            end
                    end
                case 'cell'
                    if not(isempty(arg_one))
                        m = size(arg_one,1);
                        n = size(arg_one,2);
                        obj(m,n) = CQuantity();
                        [obj(:).formula_] = arg_one{:};
                    end
            end
            
            
        end
    end
    
    methods % Setter Getter
        function set.dimension(obj,val)    ; obj.dimension = val ; notify(obj,'dimensionSet'); end
        function set.dimension_(obj,val)   ; obj.dimension = val ; end
        function val = get.dimension_(obj) ; val = obj.dimension ; end
    end
    
    methods % Overload Methods
        function varargout = subsref(a,s)
            
            if (a(1).dimension ~= 1) && strcmp(s(1).type,'()') && length(a) == 1 && isRef([s.subs])
                index = [s.subs{:}] - 1;
                if length(index) == 1
                    if nargout == 0
                        CQuantity('%s[%s]',a.formula,index)
                    else
                        varargout{1} = CQuantity('%s[%s]',a.formula,index);
                    end
                elseif length(index) == 2
                    if nargout == 0
                        CQuantity('%s[%s][%s]',a.formula,index(1),index(2))
                    else
                        varargout{1} = CQuantity('%s[%s][%s]',a.formula,index(1),index(2));
                    end
                end
                return
            end
            [varargout{1:nargout}] = builtin('subsref',a,s);
            
            function boolean =  isRef(x)
                boolean = length(x) == 1 ...
                    && (numel(x) == 1 && numel(x{1}) == 1 && isnumeric(x{1})) ...
                    || (numel(x) == 2 && numel(x{1}) == 1 && isnumeric(x{1}) && numel(x{2}) == 1 && isnumeric(x{2}));
            end
        end
        function varargout = subsasgn(a,s,b)
            if strcmp(s(1).type,'()') && not(strcmp(class(b), class(a)))
                constructor = str2func(class(a));
                b = constructor(num2str(b));
            end
            [varargout{1:nargout}] = builtin('subsasgn', a, s, b);
        end
    end
    
    methods(Hidden) % Mathematical Operator Overloaded
        function result = abs(q)     ; result = CQuantity('fabs(%s)' ,q)          ; end
        function result = acos(q)    ; result = CQuantity('acos(%s)' ,q)          ; end
        function result = asin(q)    ; result = CQuantity('asin(%s)' ,q)          ; end
        function result = atan(q)    ; result = CQuantity('atan(%s)' ,q)          ; end
        function result = ceil(q)    ; result = CQuantity('ceil(%s)' ,q)          ; end
        function result = exp(q)     ; result = CQuantity('exp(%s)'  ,q)          ; end
        function result = floor(q)   ; result = CQuantity('floor(%s)',q)          ; end
        function result = cos(q)     ; result = CQuantity('cos(%s)'  ,q)          ; end
        function result = sin(q)     ; result = CQuantity('sin(%s)'  ,q)          ; end
        function result = tan(q)     ; result = CQuantity('tan(%s)'  ,q)          ; end
        function result = sqrt(q)    ; result = CQuantity('sqrt(%s)' ,q)          ; end
        function result = log10(q)   ; result = CQuantity('log10(%s)',q)          ; end
        function result = log(q)     ; result = CQuantity('log(%s)'  ,q)          ; end
        function result = uplus(q)   ; result = CQuantity('%s'       ,q)          ; end
        function result = eq(q1,q2)  ; result = CQuantity('%s = %s'       ,q1,q2) ; end
        function result = min(q1,q2) ; result = CQuantity('minimum(%s,%s)',q1,q2) ; end
        function result = max(q1,q2) ; result = CQuantity('maximum(%s,%s)',q1,q2) ; end
        function result = uminus(q)
            if strcmp(q.lastop_,'uminus')
                result = CQuantity('%s',q);
                result.formula_(1) = [];
                result.lastop_ = '';
            else
                str = parenthesis(q,'-','+','uminus');
                result = CQuantity(['-' str],q);
                result.lastop_ = {'uminus'};
            end
        end
        function result = plus(q1,q2)
            if isnull(q1),result = q2;return;end
            if isnull(q2),result = q1;return;end
            if isa(q2,'Quantity') && strcmp(q2.lastop_,'uminus')
                result = q1 - uminus(q2);return;
            end
            result = CQuantity('%s + %s',q1,q2);
            result.lastop_ = {'+'};
        end
        function result = minus(q1,q2)
            if isnull(q1) ; result = uminus(q2)              ; return ; end
            if isnull(q2) ; result = q1                      ; return ; end
            if strcmp(q1,q2)       ; result = Constant(0)             ; return ; end
            if strcmp(q2.lastop_, 'uminus') ; result = q1 + -q2 ; return ; end
            str = parenthesis(q2,'-','+');
            result = CQuantity(['%s - ' str],q1,q2);
            result.lastop_ = {'-'};
        end
        function result = mtimes(q1,q2)
            if isconstant(q1) || isconstant(q2)
                if isnull(q1) || isnull(q2)
                    result = Constant(0)   ; return
                elseif isone(q1)
                    result = q2            ; return
                elseif isone(q2)
                    result = q1            ; return
                elseif isminus(q1)
                    result = uminus(q2)    ; return
                elseif isminus(q2)
                    result = uminus(q1)    ; return
                end
            end
            str1 = parenthesis(q1,'-','+');
            str2 = parenthesis(q2,'-','+','\');
            result = CQuantity([str1 ' * ' str2],q1,q2);
            result.lastop_ = {'*'};
        end
        function result = mrdivide(q1,q2)
            str1 = parenthesis(q1,'-','+');
            str2 = parenthesis(q2,'-','+','/','\','*');
            result = CQuantity([str1 ' / ' str2],q1,q2);
            result.lastop_ = {'/'};
        end
        function result = mpower(q1,q2)
            result = CQuantity('mpower(%s,%s)',q1,q2);
        end
        function result = mod(q1,q2)
            if strcmp(q1,q2)       ; result = q1          ; return ; end
            if isnull(q2) ; result = Constant(0) ; return ; end
            result = CQuantity('mod(%s,%s)',q1,q2);
        end
        function result = sum(q)
            result = q(1);
            for i = 2:numel(q)
                result = result + q(i);
            end
        end
        function result = prod(q)
            result = q(1);
            for i = 2:numel(q)
                result = result * q(i);
            end
        end
    end
end
