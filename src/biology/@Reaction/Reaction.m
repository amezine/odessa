classdef Reaction < Function
    % REACTION Represent a chemical reaction
    %
    % Reaction properties:
    %   rate        - Reaction rate
    %   reactant    - Consumed specie during reaction
    %   product     - Produced specie during reaction
    %   modifier    - Specie that modify the reaction rate
    %
    % Reaction methods:
    %   Reaction/Reaction - Reaction Constructor
    %
    % See Also
    %   Function
    
    properties (Dependent)
        rate % Function
    end
    
    properties
        reactant % Specie
        product  % Specie
        modifier % Specie
    end
    
    properties (Hidden,Dependent)
        rate_
    end
    
    events
        rateSet
    end
    
    methods % Constructor
        function obj = Reaction(varargin)
            % REACTION Construct Reaction objects
            %   A reaction objects represents a chemical reaction. It captures the
            %   the chemical species that participe to the reaction(reactant,
            %   product, modifier). It also quantifies the rate of the Reaction
            %
            % Definition
            %   REACTANT is the chemical specie consumed during the
            %   reaction
            %
            %   PRODUCT is the chemical specie product during the reaction
            %
            %   MODIFIER is chemical specie that modify the rate of the
            %   reaction
            %
            % Syntax
            %   r = Reaction;
            %   r = Reaction(rate)
            %   r = Reaction(rate,...)
            %
            % Input Argument
            %   rate | Expression | Symbol expression that represent the reaction rate
            %
            % See Also
            %   Specie.addReaction
            
            obj@Function(varargin{:});
        end
    end
    
    methods % Accessor
        function set.rate(obj, val)   ; obj.formula_ = val  ; notify(obj,'rateSet'); end
        function set.rate_(obj, val)  ; obj.formula_ = val  ; end
        
        function val = get.rate(obj)  ; val = obj.formula   ; end
        function val = get.rate_(obj) ; val = obj.formula_  ; end
    end
end
