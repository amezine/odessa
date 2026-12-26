classdef Fraction < Expression
    
    properties
        numerator
        denominator
    end
    
    properties (Hidden)
        lastop_ = '/'
    end
    
    methods
        function obj = Fraction(format,numerator, denominator)
            obj@Expression(format, numerator, denominator,'numerator',numerator,'denominator',denominator);
        end
        
        function result = mrdivide(a, b)
            if isa(a, 'Fraction')
                if isa(b, 'Fraction')
                    result = a * inverse(b);
                else
                    result = Fraction('\\frac{%s}{%s}', a.numerator, a.denominator * b);
                end
            else % b is the fraction
                result = Fraction('\\frac{%s}{%s}', a * b.denominator, b.numerator);
            end
        end
        
        function result = inverse(fraction)
            result = Fraction(fraction.denominator, fraction.numertor);
        end
        
        function args  = getArgin(obj)
            args = [obj.numerator.getArgin;obj.denominator.getArgin];
        end
    end
    
end
