function varargout = learn(obj,varargin)
% LEARN Learn the model from all available data

[varargout{1:nargout}] = learn([obj.model],[obj.data],varargin{:});

end
