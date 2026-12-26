function [MM,PP,covStates] = run(obj, model, data, varargin)
% LEARN Estimate the parameter of the Ode
%
% Syntax
%   [MM,PP,covStates] = learn(model,data)
%   [MM,PP,covStates] = learn(model,data,M,P,SIGMA,learner,maxIter,treshold,mode)
%
% Input Arguments
%   data    | TimeSeries      | timeseries of observation
%           | NxT - double    | matrix of observation
%
% Optional Arguments
%   MM       | P   - double     | mean of prior parameter
%   PP       | PxP - double     | covariance of prior parameter
%   SIGMA    | NxN - double     | covariance matrix of the gaussian noise associated to the observed data
%   learner  | function_handle  | method used to estimate the model
%   maxIter  | double           | number of iterations
%   treshold | double           | treshold apply to the sum of the covariance matrix to stop the iteration
%   mode     | 'batch'/'online' | determine how data are combined
%
% Output
%   MM | double | mean of the posterior distribution on parameters
%   PP | double | covariance of the posterior distribution on parameters
%
% See Also
%   Ode.simulate

if nargin == 1 ; help obj.run; return ; end

[maxIter,mode,treshold,MM,PP,SIGMA,hyper_parameter{1:3}] = argchk(varargin,...
    '-maxIter'  , 1        ,...
    '-mode'     , 'batch'  ,...
    '-treshold' , 0        ,...
    '-MM'       , []       ,...
    '-PP'       , []       ,...
    '-SIGMA'    , 1        ,...
    '-alpha'    , obj.alpha,...
    '-beta'     , obj.beta ,...
    '-kappa'    , obj.kappa);

model.update;

if numel(model) > 1 && strcmp(mode,'online')
    for i = 1:numel(data)
        [MM,PP] = obj.run(model(i),data(i),MM,PP,SIGMA,varargin{:});
    end
    return
end

% Extract Observation
switch class(data)
    case {'TimeSeries','timeseries','struct'}
        time = unique(vertcat(data.time));
        data = [data.data]';
    otherwise
        time = 0:size(data,2);
end

parameter = model.parameter;

if ~isempty(parameter)
    parameter = parameter(~parameter.isAssigned);
    % Default Prior Mean
    if isempty(MM)
        Min = [parameter.min];
        Max = [parameter.max];
        MM = Min(:) + (Max(:) - Min(:)) .* rand(size(Min(:)));
    else
        MM = MM(:);
    end
end

% Default Prior Covariance
if isempty(PP)
    PP = 0.5*ones(numel(parameter),1);
elseif numel(PP) == 1
    assert(numel(MM) == numel(parameter),'The number of parameter value, must match the number of unassigned parameter');
    PP = repmat(PP,numel(MM),1);
end

funOde = {model.simulator};

% Interval integration
deltaT = [time(:);0] - [0;time(:)];
deltaT = deltaT(2:end-1);

if (length(time) ~= size(data,2))
    data = data';
end
meanIntialState = data(:,1);
data = data(:,2:end);

% DIMENSIONS
if isempty(model(1).parameter)
    unassigned = true;
    paramDim = 0;                  % Number of parameter to predict
else
    unassigned =~ model(1).parameter.isAssigned(); % Index of parameter unassigned
    paramDim = nnz(unassigned);                  % Number of parameter to predict
end

T = length(deltaT);                          % Number of observed time point
stateDim = numel([model.state]);             % Number of state

assert(any(unassigned),'All parameter are assigned');

% INDEX
paramIndex = 1:paramDim;              % index of parameter in augmented state vector
stateIndex = paramDim + (1:stateDim); % index of state in augmented state vector
obsIndex   = cell(T,1);               % index for observed states
observable = ~isnan(data);    % index of not hidden observation

obsCell      = cell(T,1);
measureNoise = cell(T,1);
processNoise = zeros(stateDim + paramDim);

for t = 1:T
    obsIndex{t} = stateIndex(observable(:,t));
    obsCell{t}  = data(observable(:,t),t);
end

switch class(SIGMA)
    case 'cell'
        measureNoise = cellfun(@diag,SIGMA(2:end),'UniformOutput',false);
        covInitialState = diag(SIGMA{1});
    case 'double'
        for t = 1:T
            measureNoise{t} = SIGMA .* eye(length(obsIndex{t}));
        end
        covInitialState =  zeros(stateDim);
    otherwise
        error('Invalid Covariance Noise Definition')
end

if ~isempty(parameter)
    Minimum = repmat([parameter.min]',1,2*(stateDim + paramDim) + 1);
    Maximum = repmat([parameter.max]',1,2*(stateDim + paramDim) + 1);
    Niter = size(MM,2);
else
    Niter = 1;
end

% Prior definition
for iM = 1:Niter
    if size(MM,2) > 1 ; Workbar('Iteration on Prior', iM / size(MM,2)); end
    
    if ~isempty(parameter)
        muPrior  = [MM(:,iM);meanIntialState(:)];
    else
        muPrior  = meanIntialState(:);
    end
    
    if size(PP,1) == size(PP,2)
        covPrior = blkdiag(PP,covInitialState);
    else
        covPrior = blkdiag(diag(PP),covInitialState);
    end
    
    run = 0; early_stop = false ; NbFail = 0;
    
    while (run < maxIter && ~early_stop)
        try
            run = run + 1;
            if maxIter > 1 ; early_stop = Workbar('Learning', run / maxIter); end
            
            [muPosterior,covPosterior] = obj.filter(obsCell,@stateFct,@obsFct,processNoise,measureNoise,muPrior,covPrior, hyper_parameter{:});
            muPrior(paramIndex)             = muPosterior(paramIndex,end);
            covPrior(paramIndex,paramIndex) = covPosterior(paramIndex,paramIndex,end);
            if treshold
                % Apply
                switch run
                    case 2
                        tr(2) = sum(covPosterior(:));
                    case 1
                        tr(1) = sum(covPosterior(:));
                    otherwise
                        newTr = sum(abs(covPosterior(:)));
                        early_stop = (1 - (newTr - tr(2)) / (tr(2) - tr(1)))*100 < treshold;
                        tr(1) = tr(2);
                        tr(2) = newTr;
                end
            end
        catch ME
            NbFail = NbFail + 1;
            if NbFail >= min(10,maxIter) ; error(ME.message) ; end
        end
    end
    
    % Build output
    if nargout > 0
        MM(:,iM) = muPrior(paramIndex);
        if nargout > 1
            if size(PP,2) > 1
                PP = covPrior(paramIndex,paramIndex);
            else
                PP = diag(covPrior(paramIndex,paramIndex));
            end
        end
        if nargout > 2
            covStates = [diag(covInitialState) zeros(length(stateIndex),size(covPosterior,3))];
            for i = 1:size(covPosterior,3)
                covStates(:,i+1) = diag(covPosterior(stateIndex,stateIndex,i));
            end
        end
    else
        ts = TimeSeries([meanIntialState data]',time);
        ts.name = model(1).name;
        model.load(...
            'observations'   , ts,...
            'meanParameters' , muPrior(paramIndex),...
            'covParameters'  , diag(covPrior(paramIndex,paramIndex)),...
            'covNoise'       , SIGMA);
    end
    
end

    function augStateNext = stateFct(augStatePrevious,t_k)
        
        augStatePrevious = abs(augStatePrevious);
        state = augStatePrevious(stateIndex,:);
        param = augStatePrevious(paramIndex,:);
        param = max(Minimum(:,1:size(param,2)),param);
        param = min(Maximum(:,1:size(param,2)),param);
        
        n_model = numel(funOde);
        n_state = size(state,1)/n_model;
        
        for k = 1:n_model
            f = funOde{k};
            index = 1+(k-1)*n_state:k*n_state;
            for p = 1:size(param,2)
                state(index,p) = f(deltaT(t_k),state(index,p),param(:,p));
            end
        end
        augStateNext = real([param;state]);
    end

    function observableState = obsFct(augState,t)
        if numel(t) > 1
            for k = 1:size(augState,3)
                observableState{k} = augState(obsIndex{t(k)},:,k);
            end
            observableState = vertcat(observableState{:});
        else
            observableState = augState(obsIndex{t},:);
        end
    end
end
