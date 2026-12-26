function varargout = latex( varargin )
% LATEX Convert an expression in a Latex object
%
% See Also
%   Latex



switch nargout
    case 0
        for i = 1:nargin
            assignin('caller',varargin{i},Latex(varargin{i}));
        end
    case 1
        formula = strcat(varargin{:});
        var = symvar(formula);
        if numel(var)==1 && strcmp(var,formula)
            varargout{1} = Latex(varargin{:});
        else      
            f = Function();
            f.argin_ = variables(var{:});
            f.formula_ = formula;
            expression = f.function_handle;
            f.delete();
            [var{1:numel(var)}] = latex(var{:});
            varargout{1} = feval(expression,var{:});
        end
    case nargin
        varargout = cell(Latex(varargin));
    otherwise
        error('Number of output argument must be 0, 1 or nargin')
end

end
