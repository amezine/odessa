function species(varargin)
% SPECIES Shortcut for constructing Specie objects.
%
% Syntax
%   species specie1 specie2 ... specieN
%
% See Also
%   Specie, Gene, genes, MRna, mrnas, Protein, proteins, Oligomer

switch nargout
    case 0
        for i = 1:nargin
            assignin('caller',varargin{i},Specie(varargin{i}));
        end
    case 1
        varargout{1} = Specie(varargin);
    case nargin
        varargout = cell(Specie(varargin));
    otherwise
        error('Number of output argument must be 0, 1 or nargin')
end

end
% Author  : A.Mezine
% Version : 06/05/2013
