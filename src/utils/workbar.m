% WORKBAR enable or disable workbar
%
% Syntax
%   workbar enable
%   workbar on
%   workbar(1)
%   workbar disable
%   workbar off
%   workbar
%   status = workbar
%
% See Also
%   Workbar, uipref


function varargout = workbar( on_off )

if nargin == 0
    if ~ispref('Odessa', 'Workbar')
        addpref('Odessa','Workbar',false);
    else
        if nargout == 0
            disp(getpref('Odessa','Workbar'));
        else
            varargout{1} = getpref('Odessa','Workbar');
        end
    end
    return
end

switch lower(on_off)
    case {'on' , '1', 1, 'enable' }
        clear Workbar
        if ispref('Odessa', 'Workbar')
            setpref('Odessa','Workbar',true);
        else
            addpref('Odessa','Workbar',true);
        end
    case {'off', '0', 0, 'disable'}
        clear Workbar
        if ispref('Odessa', 'Workbar')
            setpref('Odessa','Workbar',false);
        else
            addpref('Odessa','Workbar',false);
        end
    case {'close'}
        Workbar closeall;
end

end
