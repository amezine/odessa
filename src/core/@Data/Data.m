classdef Data < Entity
    % DATA Abstract Class for Data objects
    %
    % Data properties:
    %   data - Abstract property to contain information
    %
    % Data methods:
    %   plot - Abstract method that plot the data in an appropriate way
    
    properties (Abstract = true)
        data % Standard type data
    end
    
    events
        dataSet % Triggered when the data property are modified
    end
    
    methods (Abstract = true)
        h = plot(obj,varargin)
    end
    
    methods
        function data = Data(varargin)
            data@Entity(varargin{:});
        end        
    end
    
    methods % Data Information
        function varargout = mean(obj,varargin) ; [varargout{1:nargout}] = mean(obj.data,varargin{:}) ; end
        function varargout = var(obj,varargin)  ; [varargout{1:nargout}] = var(obj.data,varargin{:})  ; end
        function varargout = std(obj,varargin)  ; [varargout{1:nargout}] = std(obj.data,varargin{:})  ; end
        function varargout = cov(obj,varargin)  ; [varargout{1:nargout}] = cov(obj.data,varargin{:})  ; end
        function varargout = sum(obj,varargin)  ; [varargout{1:nargout}] = sum(obj.data,varargin{:})  ; end
    end
end
