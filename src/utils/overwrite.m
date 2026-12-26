% OVERWRITE Enable or disable overwritting of genfilename function
%
% Syntax
%   status = overwrite
%   overwrite enable
%   overwrite on
%   overwrite(1)
%   overwrite disable
%   overwrite off
%   overwrite(0)
%   overwrite
%
% Output Argument
%   Status | logical | return 1 if genfilename overwrite else 0.
%
% See Also
%   genfilename, uipref


function varargout = overwrite( on_off )

if nargin == 0
    if ~ispref('Odessa', 'Overwrite')
        addpref('Odessa','Overwrite',false);
    else
        if nargout == 0
            disp(getpref('Odessa','Overwrite'));
        else
            varargout{1} = getpref('Odessa','Overwrite');
        end
    end
    return
end

switch lower(on_off)
    case {'on' , '1', 1, 'enable' }
        status = true;
    case {'off', '0', 0, 'disable'}
        status = false;
    otherwise
        help(mfilename);
        error('Invalid Input Argument');
end

clear genfilename
if ispref('Odessa', 'Overwrite')
    setpref('Odessa','Overwrite',status);
else
    addpref('Odessa','Overwrite',status);
end

end
