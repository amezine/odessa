classdef Specie < State
    % SPECIE Construct specie objects
    properties (Dependent)
        activation
        inhibition
        reaction
        rule
    end
    
    properties (Hidden)
        activation_
        inhibition_
        reaction_
        rule_      = NaN;
    end
    
    events
        activationSet
        inhibitionSet
        reactionSet
        ruleSet
    end
    
    methods % Constructor
        function obj = Specie(varargin)
            % Specie Construct Specie object
            obj@State(varargin{:});
        end
        function varargout = colon(varargin)
            % Colon Construct Oligomer
            if nargout
                [varargout{1:nargout}] = Oligomer(varargin{:});
            else
                colon@Entity(varargin{:});
            end
        end
    end
    
    methods % Accessor
        function val = get.rule(obj)       ; val = obj.getRule       ; end
        function val = get.reaction(obj)   ; val = obj.getReaction   ; end
        function val = get.inhibition(obj) ; val = obj.getInhibition ; end
        function val = get.activation(obj) ; val = obj.getActivation ; end
        
        function val = getRule(obj)
            if not(isa(obj.rule_,'function_handle'))
                obj.setDefaultRule;
            end
            val = obj.rule_;
        end
        function val = getReaction(obj)
            val = obj.reaction_;
        end
        function val = getInhibition(obj)
            val = obj.inhibition_;
        end
        function val = getActivation(obj)
            val = obj.activation_;
        end
        
        function setDefaultRule(obj)        ; obj.rule_ = @(specie) (specie' == specie.reaction.sum); end
        
        function set.reaction(obj,val)    ; obj.equation_   = NaN ; obj.reaction_   = val       ; notify(obj,'reactionSet')   ; end
        function set.activation(obj,val)  ; obj.activation_ = val ; notify(obj,'activationSet') ; end
        function set.inhibition(obj,val)  ; obj.inhibition_ = val ; notify(obj,'inhibitionSet') ; end
        function set.rule(obj,val)        ; obj.rule_       = val ; notify(obj,'ruleSet')       ; end
        
        function set.reaction_(obj,val)
            if isa(val,'Reaction')
                obj.reaction_ = val;
            else
                obj.reaction_ = Reaction(val);
            end
        end
    end
    
    methods % Override Methods
        function val = getEquation(obj)
            if isnan(obj.equation_)
                obj.rule(obj);
            end
            val = obj.equation_;
        end
        function setDefaultDescription(obj) ; obj.description_ = 'Chemical Specie'              ; end
    end
    
    methods
        function update(obj,evtData,source)
            for i = 1:numel(obj)
                obj(i).rule(obj);
            end
        end
    end
end
