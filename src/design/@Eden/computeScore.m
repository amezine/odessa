function [ score ] = computeScore( obj,hypothesis )
% COMPUTESCORE Compute the score function for a set of hypothesis
%
% Syntax
%   score = obj.computeScore(hypothesis)
%   score = obj.computeScore()
%
% Description
%   score = obj.computeScore(hypothesis) simulate the model inside the Eden
%   object and compare then compare the data. It return the mean squared
%   error.
%
%   score = obj.computeScore() is the same than  :
%   score = obj.computeScore([obj.hypothesis])

if nargin == 1
    hypothesis = obj.hypothesis;
end

score = zeros(1,size(hypothesis,2));

for i = 1:size(hypothesis,2)
    Workbar('Compute Score',i/size(hypothesis,2));
    ts = simulate(obj,[obj.data(1).time],[],hypothesis(:,i));
    
    y = [ts.data];
    delete(ts);
    
    d = [obj.data.data];
    s = (y(:) - d(:)).^2;
    s = s(~isnan(s));
    score(i) = -log(sqrt(sum(s))/numel(s));
end

end
