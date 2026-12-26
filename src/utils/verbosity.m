function varargout = verbosity( on_off )
% VERBOSITY Enable or disable verbose
%
% Syntax
%   verbosity enable
%   verbosity on
%   verbosity(1)
%   verbosity disable
%   verbosity off
%   verbosity
%   status = verbosity
%
% See Also
%   verbose, Workbar, workbar, uipref

if nargin == 0
    if ~ispref('Odessa', 'verbosity')
        addpref('Odessa','verbosity',false);
        disp(false);
    else
        if nargout == 0
            disp(getpref('Odessa','verbosity'));
        else
            varargout{1} = getpref('Odessa','verbosity');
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

clear verbose
if ispref('Odessa', 'verbosity')
    setpref('Odessa','verbosity',status);
else
    addpref('Odessa','verbosity',status);
end

end
