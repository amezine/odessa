function analyze(model, tspan, data, M, P)
% ANALYZE method display the results of a bayesian estimation
%
% Syntax
%   model.analyze(tspan, data, meanParameters, covParameters)
%
% Input
%   model           : Ode    : the model estimated
%   tspan           : double : vector of observation times
%   data            : double : timeseries of the observation used for the simulations
%   meanParameters  : double : mean of estimated parameters
%   covParameters   : double : variance of estimated parameters
%
% Output
%   display a figure per states that show parameters value and variance in
%   a box plot the fitting between the simulated data and observations
%
% see also
%   Model.estimate

s = [model.state];
namesP = model.listParameter;
[tspan,simulation] = model.simulate(tspan,[],M);

if length(size(P)) == 3
    P(1) = diag(P(1));
end

for i = 1:length(s)
    s_i = s(i);
    figure('name', s_i.name)
    
    subplot(121)
    param = classify(s_i.equation.argin,'Parameter');
    
    index = ismember(namesP,{param.name});
    if any(index)
        X = [M(index,1) - sqrt(P(index,1)) M(index,1) M(index, 1) + sqrt(P(index,1))]';
        boxplot(X, namesP(index), 'orientation', 'horizontal');
    end
    
    hold on
    
    subplot(122)
    
    hold on
    plot(tspan, simulation(i,:))
    plot(tspan, data(:,i), 'o', 'color', 'red')
    hold off
    
    xlabel('time')
    ylabel('concentration (nM)')
    title(['estimation of ' s_i.name])
end

end
