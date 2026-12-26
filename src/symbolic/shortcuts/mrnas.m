function varargout = mrnas(varargin)
% MRNAS Shortcut for constructing MRna objects. objects are written the workspace 
%
% Syntax
%   mrnas mrna1 mrna2 ... mrnaN
%
% See Also
%   MRna,Gene,genes,Specie,species,Protein,proteins,Oligomer

switch nargout
    case 0
        for i = 1:nargin
            assignin('caller',varargin{i},MRna(varargin{i}));
        end
    case nargin
        varargout = cell(MRna(varargin));
    case 1
        varargout{1} = MRna(varargin);
    otherwise
        error('Number of output argument must be 0, 1 or nargin')
end

end
