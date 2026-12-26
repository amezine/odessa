classdef Latex < Expression
    
    properties (Hidden)
        lastop_
    end
    
    methods % Constructor
        function obj = Latex(arg_one,varargin)
            
            if nargin == 0 ; return ; end
            
            if ischar(arg_one) && any(strfind(arg_one,'%s'))
                argsNames    = cellfun(@num2str,varargin,'UniformOutput',false);
                obj.format_  = arg_one;
                obj.formula_ = sprintf(arg_one,argsNames{:});
            else
                if isempty(arg_one)
                    obj = Latex ; return
                end
                switch class(arg_one)
                    case 'char'
                        obj.set_('formula',symbolize(arg_one),varargin{:});
                    case 'cell'
                        m = size(arg_one,1);
                        n = size(arg_one,2);
                        constructor = str2func(class(obj));
                        obj(m,n) = constructor();
                        arg_one = cellfun(@symbolize,arg_one,'UniformOutput',false);
                        obj.set_('formula',arg_one,varargin{:});
                end
            end
            function name = symbolize(name)
                persistent grec_letter
                
                if isempty(grec_letter)
                    grec_letter = {...
                        'alpha','beta'   ,'gamma','delta'   ,'epsilon','varepsilon','lambda'...
                        'zeta' ,'eta'    ,'theta','vartheta','iota'   ,'kappa'     ,'varrho'...
                        'mu'   ,'nu'     ,'xi'   ,'pi'      ,'varpi'  ,'rho'       ,'sigma',...
                        'tau'  ,'upsilon','phi'  ,'varphi'  ,'chi'    ,'psi'       ,'omega'};
                end
                
                index = strfind(name,'_');
                
                if ~isempty(index)
                    prefix = name(1:index(1)-1);
                    suffix = name(index(1):end);
                    suffix = [suffix(1) '{' strrep(suffix(2:end),'_','\_') '}'];
                else
                    prefix = name;
                    suffix = [];
                end
                name = [prefix suffix];
                if any(strcmpi(prefix,grec_letter))
                    name = ['\' name];
                end
            end
        end
        function dobj = Derivative(varargin)
            dobj = LatexFunction('\\frac{d^{%s}%s}{d%s^{%s}}',varargin{[3 1 2 3]});
        end
        function obj = getArgin(obj) ; end
        function obj = Function(varargin) ; obj = Latex(varargin{:}); end
    end
    
    methods (Hidden) % Overloaded
        function setDefaultDescription(obj) ; obj.description_ = 'Latex Symbolic Expression' ; end
    end
    
    methods (Hidden)
        % Trigonometric
        function result = acos(obj)      ; result = acos@Expression(obj)           ; end
        function result = acosd(obj)     ; result = acosd@Expression(obj)          ; end
        function result = acosh(obj)     ; result = acosh@Expression(obj)          ; end
        function result = acot(obj)      ; result = acot@Expression(obj)           ; end
        function result = acotd(obj)     ; result = acotd@Expression(obj)          ; end
        function result = acoth(obj)     ; result = acoth@Expression(obj)          ; end
        function result = acsc(obj)      ; result = acsc@Expression(obj)           ; end
        function result = acscd(obj)     ; result = acscd@Expression(obj)          ; end
        function result = acsch(obj)     ; result = acsch@Expression(obj)          ; end
        function result = asec(obj)      ; result = asec@Expression(obj)           ; end
        function result = asecd(obj)     ; result = asecd@Expression(obj)          ; end
        function result = asech(obj)     ; result = asech@Expression(obj)          ; end
        function result = asin(obj)      ; result = asin@Expression(obj)           ; end
        function result = asind(obj)     ; result = asind@Expression(obj)          ; end
        function result = asinh(obj)     ; result = asinh@Expression(obj)          ; end
        function result = atan(obj)      ; result = atan@Expression(obj)           ; end
        function result = atan2(obj)     ; result = atan2@Expression(obj)          ; end
        function result = atand(obj)     ; result = atand@Expression(obj)          ; end
        function result = atanh(obj)     ; result = atanh@Expression(obj)          ; end
        function result = cos(obj)       ; result = cos@Expression(obj)            ; end
        function result = cosh(obj)      ; result = cosh@Expression(obj)           ; end
        function result = cosd(obj)      ; result = cosd@Expression(obj)           ; end
        function result = cot(obj)       ; result = cot@Expression(obj)            ; end
        function result = coth(obj)      ; result = coth@Expression(obj)           ; end
        function result = cotd(obj)      ; result = cotd@Expression(obj)           ; end
        function result = csc(obj)       ; result = csc@Expression(obj)            ; end
        function result = csch(obj)      ; result = csch@Expression(obj)           ; end
        function result = cscd(obj)      ; result = cscd@Expression(obj)           ; end
        function result = hypot(obj)     ; result = hypot@Expression(obj)          ; end
        function result = sec(obj)       ; result = sec@Expression(obj)            ; end
        function result = secd(obj)      ; result = secd@Expression(obj)           ; end
        function result = sech(obj)      ; result = sech@Expression(obj)           ; end
        function result = sin(obj)       ; result = sin@Expression(obj)            ; end
        function result = sind(obj)      ; result = sind@Expression(obj)           ; end
        function result = sinh(obj)      ; result = sinh@Expression(obj)           ; end
        function result = tan(obj)       ; result = tan@Expression(obj)            ; end
        function result = tand(obj)      ; result = tand@Expression(obj)           ; end
        function result = tanh(obj)      ; result = tanh@Expression(obj)           ; end
        
        % Exponential
        function result = exp(obj)       ; result = Latex('e^{%s}'        ,obj)    ; end
        function result = log(obj)       ; result = Latex('ln(%s)'        ,obj)    ; end
        function result = log10(obj)     ; result = Latex('log_{10}(%s)'  ,obj)    ; end
        function result = sqrt(obj)      ; result = Latex('\\sqrt{%s}'    ,obj)    ; end
        function result = nthroot(obj,n) ; result = Latex('\\sqrt[%s]{%s}',n,obj)  ; end
        
        % Complex
        function result = abs(obj)       ; result = Latex('|%s|'     ,obj)          ; end
        
        % Logical Operators
        function result = ge(obj1,obj2)  ; result = Latex('%s \\ge %s',obj1, obj2)  ; end
        function result = le(obj1,obj2)  ; result = Latex('%s \\le %s',obj1, obj2)  ; end
        function result = gt(obj1,obj2)  ; result = Latex('%s > %s'   ,obj1, obj2)  ; end
        function result = lt(obj1,obj2)  ; result = Latex('%s < %s'   ,obj1, obj2)  ; end
        function result = eq(obj1,obj2)  ; result = Latex('%s = %s'   ,obj1, obj2)  ; end
        function result = Eq(obj1,obj2)  ; result = Latex('%s == %s'  ,obj1, obj2)  ; end
        function result = Max(obj1,obj2) ; result = Latex('max(%s,%s)',obj1, obj2)  ; end
        function result = Min(obj1,obj2) ; result = Latex('min(%s,%s)',obj1, obj2)  ; end
        
        % Matrix Operators
        function result = ctranspose(obj)
            if ~isempty(strfind(obj.formula,'\dot{')) && strfind(obj.formula,'\dot{')== 1
                result = set(obj,'formula',strrep(obj.formula,'\dot','\ddot'));
            else
                result = Latex('\\dot{%s}',obj);
            end
        end
        function result = transpose(obj)  ; result = Latex('%s^T'          ,obj)    ; end
        
        % Arithmetic Operators
        function result = sum(obj)          ; result = Latex('\\sum{%s}' ,obj)                  ; end
        function result = prod(obj)         ; result = Latex('\\prod{%s}',obj)                  ; end
        function result = uplus(obj)        ; result = Latex('%s'       ,obj)                  ; end
        function result = plus(varargin)    ; result = plus@Expression(varargin{:})            ; end
        function result = minus(varargin)   ; result = minus@Expression(varargin{:})           ; end
        function result = mod(varargin)     ; result = mod@Expression(varargin{:})             ; end
        function result = mrdivide(varargin); result = Fraction('\\frac{%s}{%s}', varargin{:}) ; end
        function result = mtimes(varargin)  ; result = mtimes@Expression(varargin{:})          ; end
        function result = times(varargin)   ; result = times@Expression(varargin{:})           ; end
        function result = mpower(varargin)
            result = mpower@Expression(varargin{:});
            n = strfind(result,num2str(varargin{2}));
            n = n{end};
            result.set_('formula',[result.formula(1:n-1) '{' result.formula(n:end) '}']);
        end
        function result = uminus(varargin); result = uminus@Expression(varargin{:}); end        
    end
end
