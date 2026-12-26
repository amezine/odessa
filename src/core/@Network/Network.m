classdef Network < Entity
    % NETWORK Construct a Network object
    %
    % Network Properties:
    %   nodes       - Structure that contains nodes of the network
    %   label       - List of the nodes names
    %   incidence   - Incidence matrix that represent the topology
    %   constructor - Function that read incidence to construct nodes.
    %
    % Network Constructors:
    %   network = NETWORK()
    %   network = NETWORK(Network)
    %   network = NETWORK(Matrix,@constructor)
    %
    % Description:
    %   network = NETWORK() is default constructor.
    %
    %   network = NETWORK(Network) construct a Network named name.
    %   that include network, and whose dynamic depend of the state
    %   equation of the state Network
    %
    %   network = NETWORK(Matrix,@constructor) construct a Network
    %   named name.
    %
    %   Matrix can be a matrix of size [N,N,1] or [N,N,2].
    %   if Matrix(i,j) =  1 , node i activate node j
    %   if Matrix(i,j) = -1 , node i inhibate node j
    %   if Matrix(i,j) =  0 , node i don't influence node j
    %   if Matrix(i,j) = NaN, node i can potentially activate or inhibate node j
    %
    %   @constructor is a function_handle called as Network = constructor(matrix)
    %   that interpret matrix to build a Network. you can call hill.m, ssystem.m
    %   or define yourself the function. A network is constitued of
    %   a structure of several State objects
    
    properties
        nodes       % (struct)Structure that contains nodes of the network
        label       % (cell of string) Name
        incidence   % (double) 
        constructor % (function_handle) called as Network = constructor(matrix)
    end
    
    properties (Hidden)
        nodes_
        order
    end
    
    methods % Constructor
        function network = Network(varargin)
            if nargin == 0, return; end
            
            % Get constructor
            if nargin == 2 && ischar(varargin{2})
                network.constructor = str2func(varargin{2});
            elseif nargin == 2 && isa(varargin{2},'function_handle')
                network.constructor = varargin{2};
            elseif isa(varargin{1}, 'Quantity')
                network.constructor = @(matrix) Network.default(matrix);
            end
            
            Nodes = varargin{1};
            
            % Create Nodes structure
            switch class(Nodes)
                case 'struct'
                    network.nodes = Nodes;
                case 'logical'
                    network.nodes = network.constructor(Nodes);
                    network.incidence = Nodes;
                case 'Network'
                    network = Nodes;
                otherwise
                    if isnumeric(Nodes)
                        network.nodes = network.constructor(Nodes);
                        network.incidence = Nodes;
                    else
                        network.label = {Nodes.name};
                        network.nodes = struct(Nodes);
                        [junk,network.order] = sort(classes(Nodes));%#ok
                        network.label = network.label(network.order);
                    end
            end
        end
    end
    
    methods (Static)
        function nodes = default(incidence)
            N = length(incidence);
            nodes = Node(num2cellstr(1:N));
        end
    end    
end
