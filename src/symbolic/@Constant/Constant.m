classdef Constant < Quantity
    
    methods
        function constant = Constant(varargin)
            if nargin == 0, return; end
            
            if ischar(varargin{1})
                [constant.name_] = varargin{1};
            else
                [constant.name_] = mat2str(varargin{1});
            end
            
            if nargin == 2
                constant.value = varargin{2};
            else
                constant.value = varargin{1};
            end
            [constant.formula_] = num2str(constant.value);
        end
        function value = double(constant) ; value = constant.value ; end        
    end
    
    methods
        function boolean = isConstant(obj); boolean = true ; end
    end
    
    methods(Static)
        function c = Pi   ; c = Constant('pi',pi)   ; end
        function c = Eps  ; c = Constant('eps',eps) ; end
        function c = Nan  ; c = Constant('NaN',NaN) ; end
        function c = I    ; c = Constant('i',1i)    ; end
        function c = J    ; c = Constant('j',1j)    ; end
        function c = inf  ; c = Constant('Inf',Inf) ; end
        function c = null ; c = Constant('0',0)     ; end
    end
end
