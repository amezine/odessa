function verbose(varargin)
% VERBOSE Display a formatted message in the command windows
%
% Syntax
%   VERBOSE(format, A,...)
%   VERBOSE(condition, format, A,...)
%
% Description
%   VERBOSE(format, A,...) has the same behaviour than sprintf function 
%   In addition it can be activated using the command verbosity off. In
%   contrary verbosity off.
%
%   VERBOSE(condition, format, A,...) display the message only if the
%   given condition is true
%
% Example
%
% See Also
%   verbosity, Workbar, uipref, sprintf

persistent disabled

if disabled
    return;
elseif isempty(disabled)
    if ispref('Odessa','verbosity')
        enable = getpref('Odessa','verbosity');
        disabled = not(enable);
        if disabled ; return ; end                    
    else
        disabled = true;
        addpref('Odessa','verbosity',true);
        return;
    end
end

if islogical(varargin{1})
    if varargin{1}
        display(sprintf(varargin{2:end}));
    else
        return
    end
else
    display(sprintf(varargin{:}));
end


end
