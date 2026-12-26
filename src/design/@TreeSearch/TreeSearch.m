classdef TreeSearch < Entity
    
    properties
        replacement = false
        transposition = false
    end    
    
    properties (Dependent)
        nnodes   % Number of nodes
        nodes    % Name of nodes
        parents  % Index of parent nodes
    end
    
    properties (Hidden)
        maxNode_ % Number maximal of nodes
        nodes_
        parents_
    end
    
    events
        nodesSet
        parentsSet
        policySet
    end
    
    methods % Constructor
        function obj = TreeSearch(maxNode)
            class = 'double';
            if nargin == 0
                obj.maxNode_ = 1;
            else
                obj.maxNode_ = maxNode;
                if maxNode <= intmax('uint8')
                    class = 'uint8';
                elseif maxNode < intmax('uint16')
                    class = 'uint16';
                elseif maxNode < intmax('uint32')
                    class = 'uint32';
                elseif maxNode < intmax('uint64')
                    class = 'uint64';
                else
                    class = 'single';
                end
            end
            obj.parents_ = zeros(1,obj.maxNode_,class);
            obj.nodes_   = zeros(1,obj.maxNode_,class);
            obj.parents_(1) = 1;
        end
    end
    
    methods % Getter Setter
        function nodes = get.nodes(obj)
            nodes = [obj.nodes_(1) obj.nodes_([obj.nodes_] > 0)];
        end
        
        function parents = get.parents(obj)
            parents = [obj.parents_(1) obj.parents_([obj.nodes_] > 0)];
        end
    end
    
    methods
        function index = getChildren(obj, path)
            p = obj.parents;
            n = obj.nodes;
            index = 1;
            for i = 1:numel(path)
                index = find(n == path(i) & p == index);
                n = obj.nodes(p == p(index));
            end
        end
        
        function index = getNode(obj, path)
            p = obj.parents;
            n = obj.nodes;
            index = 1;
            for i = 1:numel(path)
                index = find(n == path(i) & p == index);
            end        
        end
        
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
                        
                    end
                end
            end
            
            % Update Tree
            obj.parents_(1:numel(p)) = p;
            obj.nodes_(1:numel(p)) = n;
            
            notify(obj, 'nodesSet');
        end
        
        function remove(obj,path)
            
        end
        
        function plot(obj)
            
            treeplot([0 double(obj.parents(2:end))]);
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
