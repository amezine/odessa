classdef Input < Quantity
    % INPUT
    %   Construct a Input object
    %
    % Syntax
    %   input = Input()
    %   input = Input('name')
    %   input = Input({'name1','name2',...,'namen'})
    %
    % Description
    %   input = Input() is default constructor
    %
    %   input = Input('name') constructs a Input named name.
    %
    %   input = Input({'name1','name2',...,'namen'}) creates an matrix of Input
    %   with the same size than the cell given in argument
    %
    %   input = Input('name',m) create a column vector of Input
    %   whose element are called name_i for i = 1..m
    %
    %   input = Input('name',[m n]) create a matrix of Input
    %   whose element are called name_i_j for i = 1..m and for j = 1..n
    %   Larger dimension are not treated
    %
    %   input = Input('name',SparseMatrix) create a Vector of
    %   that contains each nonzeros elements of SparseMatrix
    %
    %   input = Input('name',BooleanMatrix) has the same
    %   effect than a sparse Matrix.
    %
    % See also
    %   inputs
    
    methods % Constructor
        function input = Input(varargin)
            input@Quantity(varargin{:})
        end
    end
    
    methods % overloaded setter getter
        function setDefaultDescription(obj) ; obj.description = 'Input'; end
    end
end
