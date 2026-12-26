% EQUATION Construct Equation object
%
% Syntax
%   e = EQUATION(lhs,rhs)
%   e = EQUATION
%
% Description
%   e = EQUATION(lhs,rhs) constructs an Equation object from two Function
%   objects lhs and rhs.
%
%   e = EQUATION is the default constructor

classdef Equation < Function
    
    properties
        leftHandSide
        rightHandSide
    end
    
    properties (Hidden,Dependent)
        leftHandSide_
        rightHandSide_
    end
    
    events
        leftHandSideSet
        rightHandSideSet
    end
    
    methods % Constructor
        function equation = Equation(varargin)
            switch nargin
                case 0
                    lhs = Zeros(1);
                    rhs = Zeros(1);
                case 2
                    lhs = Function(varargin{1});
                    rhs = Function(varargin{2});
                otherwise
                    error('Odessa:Equation','Equation Constructor request 0 or 2 input arguments')
            end
            equation@Function('%s == %s',lhs,rhs,'leftHandSide',lhs,'rightHandSide',rhs);
            
        end
    end
    
    methods % Getter Setter
        function set.leftHandSide(obj,lhs)   ; obj.leftHandSide  = lhs ; notify(obj,'leftHandSideSet')  ; end
        function set.rightHandSide(obj,rhs)  ; obj.rightHandSide = rhs ; notify(obj,'rightHandSideSet') ; end
        function set.leftHandSide_(obj,lhs)  ; obj.leftHandSide  = lhs ; end
        function set.rightHandSide_(obj,rhs) ; obj.rightHandSide = rhs ; end
    end
    
end
