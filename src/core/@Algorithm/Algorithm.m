classdef Algorithm < Entity
    % ALGORITHM Abstract Class for Algorithm objects
    %
    % ALGORITHM methods:
    %	run - Abstract method to implement
    
    methods (Abstract)
        varargout = run(algo) % run Execute the algortihm
    end
    
    methods (Hidden)
        function varargout = addlistener(varargin) ; [varargout{1:nargout}] = addlistener@Entity(varargin{:}) ; end
        function varargout = cell(varargin)        ; [varargout{1:nargout}] = cell@Entity(varargin{:})        ; end
        function varargout = find(varargin)        ; [varargout{1:nargout}] = find@Entity(varargin{:})        ; end
        function varargout = findobj(varargin)     ; [varargout{1:nargout}] = findobj@Entity(varargin{:})     ; end
        function varargout = findprop(varargin)    ; [varargout{1:nargout}] = findprop@Entity(varargin{:})    ; end
        function varargout = notify(varargin)      ; [varargout{1:nargout}] = notify@Entity(varargin{:})      ; end
        function varargout = strcmp(varargin)      ; [varargout{1:nargout}] = strcmp@Entity(varargin{:})      ; end
        function varargout = strcmpi(varargin)     ; [varargout{1:nargout}] = strcmpi@Entity(varargin{:})     ; end
        function varargout = rename(varargin)      ; [varargout{1:nargout}] = rename@Entity(varargin{:})      ; end
        function varargout = describe(varargin)    ; [varargout{1:nargout}] = describe@Entity(varargin{:})    ; end
        function varargout = sort(varargin)        ; [varargout{1:nargout}] = sort@Entity(varargin{:})        ; end
        function varargout = sortNat(varargin)     ; [varargout{1:nargout}] = sortNat@Entity(varargin{:})     ; end
        function varargout = vertcat(varargin)     ; [varargout{1:nargout}] = vertcat@Entity(varargin{:})     ; end
        function varargout = horzcat(varargin)     ; [varargout{1:nargout}] = horzcat@Entity(varargin{:})     ; end
        function varargout = eq(varargin)          ; [varargout{1:nargout}] = eq@Entity(varargin{:})          ; end
        function varargout = who(varargin)         ; [varargout{1:nargout}] = who@Entity(varargin{:})         ; end
    end
end
