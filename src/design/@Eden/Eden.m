classdef (CaseInsensitiveProperties = true) Eden < Learner
    % EDEN Construct Eden objects
    %
    % Definition:
    %   Eden is a meta algorithm for Experiment Design to
    %   identify a parametric model.
    %
    % Eden properties:
    %   model      - Model object that simulate experiment
    %   budget     - Positive scalar allocate to experiment
    %   data       - Set of available data for learning the model
    %   experiment - Describe the experiment appliable on the model
    %   hypothesis - Real matrix of eligible parameter for the model
    %
    % Eden Constructor:
    %   obj = Eden(...)
    %   obj = Eden(model,budget,data,experiment,hypothesis)
    %   obj = Eden('-model',model,'-budget',budget,'-data',data,...
    %   '-experiment',experiment,'-hypothesis',hypothesis)
    %
    % See Also:
    %   Model, Experiment
    
    properties
        model
        designer
        budget
        data
        experiment
        hypothesis
    end
    
    methods % Constructor
        function eden = Eden(varargin)
            % EDEN Construct Eden objects
            %
            % Definition
            %   Eden is a meta algorithm for Experiment Design for
            %   identification of the parametric model.
            %
            % Syntax
            %   obj = Eden(...)
            %   obj = Eden(model,budget,data,experiment,hypothesis)
            %   obj = Eden('-model',model,'-budget',budget,'-data',data,...
            %   '-experiment',experiment,'-hypothesis',hypothesis)            
            %
            % Input Argument
            %   model      | Model      | Model object that simulate experiment
            %   budget     | double     | Positive scalar allocate to experiment
            %   data       | Data       | Set of available data for learning the model
            %   experiment | Experiment | Describe the experiment appliable on the model
            %   hypothesis | double     | Real matrix of eligible parameter for the model
            %
            % See Also
            %   Model, Experiment
            [...
                eden.model      ,...
                eden.budget     ,...
                eden.data       ,...
                eden.experiment ,...
                eden.hypothesis ,...
                ] = argchk(varargin,...
                '-model'     , [] ,...
                '-data'      , [] ,...
                '-budget'    , [] ,...
                '-experiment', [] ,...
                '-hypothesis', []  ...
                );
        end
    end
    
    methods
        function setDefaultName(obj)        ; obj.name_        = 'EDEN'  ; end
        function setDefaultDescription(obj) ; obj.description_ = 'Experimental Design for parameter Estimating of gene regulatory Network'  ; end
    end
end
