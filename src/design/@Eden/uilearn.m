function [M,P] = uilearn(obj,M,P,varargin)
% UILEARN Call learn methode and display vizualisation of likelihoode

hold on
k = 0;
bestScore = obj.computeScore(M);

MM = M;
[~,PP] = learn([obj.model],[obj.data],M,P,varargin{:});

while ~Workbar('Eden Learning','BUSY')% && (k - last_update) < 2 && k < 50
    [MM,PP] = learn([obj.model],[obj.data],MM,PP,varargin{:});
    score = obj.computeScore(MM);
    if score >= bestScore
        bestScore = score;
        temp = [M MM];
        last_update = k;
    else
        MM = M;
    end
    
    plot(k,score,'o');
    k = k+1;
end

Workbar('Eden Learning','close')

M = temp;

end
