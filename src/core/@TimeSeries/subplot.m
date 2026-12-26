function varargout = subplot(ts,m,n,varargin)
t1 = ts(1);
colors = colormap(lines(numel(ts)));

% Get number of axes
P = size(t1.data,2);

% Determine the number of axes per row and column

if nargin < 2 || ischar(m)
    
    if nargin > 1
        varargin = [{m} {n} varargin];
    end
    
    n = ceil(sqrt(P));
    if n*(n-1) - 10 > 0
        m = n-1;
    else
        m = n;
    end
    
end


time = t1.time;
xlabelstr = ['Time( ' t1.timeseries.timeInfo.Units ' )'];
h = zeros(P,1);
for p = 1:P
    [a,b] = ind2sub([n m],p);
%     subplot('position',[(a-0.925)/n (1-0.925*b/m) 0.88/n 0.75/m]);
    subplot('position',[(a-0.9)/n (1-0.9*b/m) 0.8/n 0.75/m]);
    hold on;
    plot(time,t1.data(:,p),'LineWidth',2,'DisplayName',t1.name,'color',colors(1,:),varargin{:});
    h(p) = gca;
    grid(gca,'on');
    xlabel(xlabelstr);
    title(t1.label(p))
end

% movegui(gcf,'center');

for i = 2:numel(ts)
    time = ts(i).time;
    for p = 1:P
        plot(h(p),time,ts(i).data(:,p),'LineWidth',2,varargin{:},'DisplayName',ts(i).name,'color',colors(i,:));
    end    
end
% returns the handle to the figure object.
if nargout > 0
    varargout{1} = h;
end
end
