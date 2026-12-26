classdef Policy < Entity
    % Generic policy interface
    %
    % authors: Olivier Cappé, Aurélien Garivier
    
    % $Id: Policy.m,v 1.6 2012-06-05 13:26:38 cappe Exp $
    
    properties
        N % Nb of times each action has been chosen
        S % Cumulated reward with each action
    end
    
    methods (Abstract = true)
        init(obj, nbActions, horizon) % to be called before a new game
        a = decision(obj)             % chooses the next action
        getReward(obj, reward)        % update after new observation
    end
    
    methods
        function [action,reward] = exploit(obj)
            [reward,action] = max(obj.N);
        end
    end
    
end
