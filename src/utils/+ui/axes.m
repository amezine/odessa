function varargout = axes( names, varargin )

if nargin == 0
    names = '';
end

import ui.Figure

f = ui.Figure(names);
[varargout{1:nargout}] = arrayfun(@(fig) axes('Parent',fig),f);

end
