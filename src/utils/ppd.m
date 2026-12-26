function varargout =  ppd()
% PPD Show (print) parent directory of the current working directory
%
% Syntax
%   PPD
%   str = PPD
%
% Description
%   PPD  displays the parent directory of the current working directory.
%
%   str = PPD returns the parent directory of the current working directory
%   int String str
%
% See also 
%   cd, pwd

varargout{1} = fileparts(pwd);

end
