classdef Baax < TreeSearch & policy.Policy
    
    properties
        budget
        reward
        experiment
        versionSpace
    end
    
    properties (Dependent)
        horizon
    end
    
    properties
        c = 1/2    % Parameter of the UCB
        nround     % Number of the round
        nvisit     % Nb of times each action has been chosen
        lastAction % Stores the last action played
        score      % Cumulated reward with each action
    end
    
    methods
        function init(obj, node, Naction)
            % INIT Initialize statistic information in the node
            %
            % Syntax
            %   obj.init(node,Naction)
            %
            % Input Arguments
            %   obj      | Baax    | Bandit based active experimenter object
            %   node     | logical | Index of the node to initialize
            %   Naction  | Integer | Number of action possible
            
            for i = 1:numel(obj)
                if nargin == 2
                    Naction = size(obj(i).nvisit,1);
                end
                obj(i).nround(1,node) = 0;
                obj(i).nvisit(:,node) = zeros(Naction,1,'uint32');
                obj(i).score(:,node)  = zeros(Naction,1,'double');
            end
        end
        
        function action = decision(obj,node)
            if any(obj.nvisit(:,node)==0)
                action = find(obj.nvisit(:,node)==0, 1);
            else
                ucb =  (obj.score(:,node))./(obj.nvisit(:,node)) + sqrt(obj.c*log(obj.nround(:,node))./(obj.nvisit(:,node)));
                m = max(ucb); I = find(ucb == m);
                action = I(1+floor(length(I)*rand));
            end
            obj.lastAction(:, node) = action;
        end
        function getReward(obj, nodes, reward)
            for iNode = nodes
                obj.nvisit(obj.lastAction(iNode), iNode) = obj.nvisit(obj.lastAction(iNode), iNode) + 1;
                obj.score(obj.lastAction(iNode), iNode) = obj.score(obj.lastAction(iNode), iNode) + reward;
                obj.nround(1,iNode) = obj.nround(1,iNode) + 1;
            end
        end
    end
    
    methods % Tree Methods
        function addNode(obj, path)
            % ADDNODE Add a new node in the tree search
            %
            % Input Argument
            %   path | Nx1 integer | sequence number of node
            %
            
            p = obj.parents;
            n = obj.nodes;

            for i = 1:size(path,1)
                index = 1;
                for j = 1:size(path,2)
                    index = index;
                    indexParent = index;
                    index = find(n == path(i,j));
                    if any(index) && any(p(index) == indexParent)
                        index = index(p(index) == indexParent);
                    else
                        % Add new Node
                        n = [n path(i,j)];
                        if j > 1
                            p = [p indexParent];
                        else
                            p = [p 1];
                        end
                        index = numel(p);
                        obj.init(index);
                    end
                end
            end
            
            % Update Tree
            obj.parents_(1:numel(p)) = p;
            obj.nodes_(1:numel(p)) = n;
            
            notify(obj, 'nodesSet');
        end        
    end
    
    methods % Constructor
        function obj = Baax(experiment,budget,reward,versionSpace,policy)
            obj@TreeSearch();
            obj.budget       = budget;
            obj.reward       = reward;
            obj.experiment   = experiment;
            obj.versionSpace = versionSpace;
            obj.init(1,numel(experiment));
        end
        
    end
    
    methods
        function horizon = get.horizon(obj)
            horizon = floor(obj.budget / min([obj.experiment.cost]));
            
            % Case without replacement
            % horizon = nnz(obj.budget >= cumsum(sort([obj.experiment.cost])))
        end
        
        function learn(obj,nplay,horizon)
            global SURROGATE
            
            Reward  = obj.reward;
            Version = obj.versionSpace;
            
            NV      = numel(Version);
            index_xp = 1:numel(obj.experiment);
            
            if nargin < 2
                nplay = 1;
            end
            
            if nargin < 3
                horizon = obj.horizon;
            end
            
            iplay = 1;
            while iplay <= nplay
                Workbar('UCT run',iplay/nplay);
                SURROGATE = Version(randi(NV));
                
                % Let Bandit of the root decide
                selected_node(1) = 1;
                Experiment(1) = obj.decision(selected_node);
                k = 1;
                
                eligible = index_xp;
                while k+1 <= horizon
                    k = k+1;
                    nk = obj.getNode(Experiment);
                    if isempty(nk)
                        obj.addNode(Experiment);
                        selected_node(k) = obj.getNode(Experiment);
                    else
                        selected_node(k) = nk;
                    end                    
                    Experiment(k) = obj.decision(selected_node(k));
                end
                
                % Propagate the reward
                payoff = Reward(Experiment);
                obj.getReward(selected_node, payoff);
                
                iplay = iplay + 1;
                Experiment = [];
                selected_node = 1;
            end
        end
        
        function design = choose(obj,node)
            m = max(obj.nvisit(:,node));
            I = find(obj.nvisit(:,node) == m);
            design = I(1+floor(length(I)*rand));
        end
        
        function uilearn(obj,nPlay,nPlayMax)
            if nargin < 3
                nPlayMax = 10000;
                if nargin < 2
                    nPlay = 1000;
                end
            end
            xpname = {obj.experiment.name};
            Ne = numel(obj.experiment);
            action_initial = 1:Ne;
            
            figure('name','Experimental Design','Units','normalized','outerposition',[0 0 1 1])
            
            h  = obj.horizon;
            ax(1) = subplot(h,2,1);
            set(ax(1),'YLim',[0.5 Ne+0.5]);
            set(ax(1),'YTick',1:Ne);
            set(ax(1),'FontSize',8);
            set(ax(1),'yticklabel',xpname);
            
            ax(2) = subplot(h,2,2);
            set(ax(2),'YLim',[0.5 Ne+0.5]);
            set(ax(2),'YTick',1:Ne);
            set(ax(2),'FontSize',8);
            set(ax(2),'yticklabel',xpname);
            k = 2;
            for i = 2:obj.horizon
                k = k + 1;
                ax(k) = subplot(h,2,k);
                set(ax(k),'YLim',[0.5 Ne-i+1+0.5]);
                set(ax(k),'YTick',1:Ne);
                set(ax(k),'FontSize',8);
                k = k + 1;
                ax(k) = subplot(h,2,k);
                set(ax(k),'YLim',[0.5 Ne-i+1+0.5]);
                set(ax(k),'YTick',1:Ne);
                set(ax(k),'FontSize',8);
            end
            
            stop = false;
            last_sequence = NaN;
            
            cnt = 0;
            while ~stop && nPlayMax > 0
                cnt = cnt + 1;
                if Workbar('Baax Learning',cnt/nPlayMax) ; stop = true ; Workbar('closeall'); break ; end
                nPlayMax = nPlayMax - nPlay;
                obj.learn(nPlay);
                
                % Correspond to the root
                sequence = [];
                action = action_initial;
                for i = 1:h
                    node = getNode(obj,sequence);
                    if numel(obj.nvisit(node)) > 0
                        gci = ax(2*i-1);
                        barh(gci,obj.nvisit(:,node));
                        set(gci,'YLim',[0.5 Ne-i+1+0.5]);
                        set(gci,'YTick',1:Ne-i+1);
                        set(gci,'FontSize',8);
                        set(gci,'yticklabel',xpname(action))
                        title(gci,['Number of visits in the Node ' num2str(i-1)]);gca;
                        gci = ax(2*i);
                        barh(gci,obj.score(:,node)./obj.nvisit(:,node));
                        set(gci,'YLim',[0.5 Ne-i+1+0.5]);
                        set(gci,'YTick',1:Ne-i+1);
                        set(gci,'FontSize',8);
                        set(gci,'yticklabel',xpname(action))
                        title(gci,['Rewards in the Node ' num2str(i-1)]);gca;
                        drawnow
                    else
                        break;
                    end
                    action_selected = choose(obj,node);
                    sequence = [sequence action_selected];
                end
                
                verbose('\t| %s | \t',xpname{sequence});
                
            end
        end
    end
    
    methods
        function demo(obj,g,nplay,horizon)
            global SURROGATE
            set(g.edgeArray.arrow,'visible','off');
            g.edgeArray.to.hide;
            Tree    = obj.tree;
            Bandit  = Tree.bandit;
            rowBandit = [Bandit{2:end}];
            Nodes   = Tree.nodes;
            Reward  = obj.reward;
            Version = obj.versionSpace;
            
            NV      = numel(Version);
            index_xp = 1:numel(obj.experiment);
            
            if nargin < 3
                nplay = 10*sum(obj.tree.nnodes);
            end
            
            if nargin < 4
                horizon = Tree.depth;
            end
            
            iplay = 1;
            while iplay <= nplay && ~Workbar('Bandit Algorithm',iplay/nplay);
                
                SURROGATE = Version(randi(NV));
                
                % Let Bandit of the root decide
                b{1} = Bandit{1};
                Experiment{1} = b{1}.decision;
                k = 1;
                
                eligible = index_xp;
                while k+1 <= horizon
                    k = k+1;
                    selected_node = Nodes{k}(:,1) == Experiment{1};
                    for j = 2:k-1
                        selected_node = selected_node & (Nodes{k}(:,j) == Experiment{j});
                    end
                    b{k} = Bandit{k}(selected_node);
                    
                    % Remove Last Experiment of set of eligible experiment
                    eligible(eligible==Experiment{end}) = [];
                    
                    if isempty(b{k}.t)
                        b{k}.init(numel(eligible));
                    elseif (b{k}.t > 2)
                        id = find(b{k} == rowBandit);
                        set(g.edgeArray.arrow(id,:),'visible','on');
                        g.edgeArray.to(id).show;
                        drawnow
                    end
                    Experiment{k} = eligible(b{k}.decision);
                end
                
                % Propagate the reward
                r = Reward([Experiment{:}]);
                for k = 1:horizon
                    b{k}.getReward(r);
                end
                
                iplay = iplay + 1;
                Experiment = [];
            end
        end
        function plot(obj)
%             treshold = mean(obj.nround);
%             treshold = 0;
%             index = obj.nround >= treshold;
            p = [0 double(obj.parents(2:end))];
%             for i = numel(index):-1:1
%                 if index(i) == 0
%                     p(p>i) = p(p>i) - 1;
%                 end
%             end
%             p = p(index);
            treeplot(p);
            h = gca;
            l = addlistener(obj,'nodesSet',@update);
            function update(evt,src)
                if ishandle(h)
                    delete(h);
                    treeplot([0 double(obj.parents(2:end))]);
                    h = gca;
                else
                    delete(l);
                end
            end
        end
    end
end
