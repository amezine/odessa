function update(obj, varargin)
% UPTADE Update the information of the model used by the simulator.
%
% Syntax
%   ode.update()
%   ode.update(filename)
%
% Input Argument
%   ode      | Ode   | Ordinary Differential Equation Model object
%   filename | char  | Valid filename without extension
%
% See also
%   Ode.build

% create file for rhs of the ode

if numel(obj) > 1
    for i = 1:numel(obj)
        update(obj(i),varargin{:});
    end
    return;
end

if isempty(obj.path) ; obj.build(varargin{:}); end

[path,functionName,ext] = fileparts(obj.path);

if ~(ismcc||isdeployed) && (exist(obj.path,'file') ~= 3) && (exist(obj.path,'file') ~= 2) && ~strcmp(ext(2:end),mexext)
    % If the file doesn't exist or is not compatible with the architecture, recreate it.
    obj.build(varargin{:});
    [~,functionName,ext] = fileparts(obj.path);
else
    addpath(path);
end

if strcmp(ext(2:end),mexext)
    solver = str2func(functionName);
    obj.simulator = @c_solve;
else
    rhs           = str2func(functionName);
    solver        = @ode45;
    obj.simulator = @matlab_solve;
end

default = get_default(obj);


    function varargout = c_solve(time,state,parameter,input)
        % Call fortran solver to solve the ODE
        
        if nargin < 1 || isempty(time)
            time = default.time;
        end
        
        if nargin < 2 || isempty(state)
            state = default.state;
        end
        
        if nargin < 4 || isempty(input)
            input = default.input;
        end
        
        if isempty(obj.parameter)
            param = [];
        else
            indexFixParam = obj.parameter.isAssigned;
            
            if numel(parameter) == nnz(indexFixParam)
                param = parameter;
            else
                if (any(indexFixParam))
                    param(indexFixParam) = default.parameter;
                end
                if (any(~indexFixParam ))
                    param(~indexFixParam) = parameter;
                end
            end
        end
        
        [varargout{1:nargout}] = solver(time,state,param,input,[1e-6 1e-8 100]);
    end

    function varargout = matlab_solve(time,state,parameter,input,varargin)
        % Call a matlab solver to solve the Ode
        
        if nargin < 1 || isempty(time)
            time = default.time;
        end
        
        if nargin < 2 || isempty(state)
            state = default.state;
        end
        
        if nargin < 4 || isempty(input)
            input = default.input;
        end
        
        if isempty(obj.parameter)
            param = [];
        else
            indexFixParam = obj.parameter.isAssigned;
            
            if numel(parameter) == nnz(indexFixParam)
                param = parameter;
            else
                if (any(indexFixParam))
                    param(indexFixParam) = default.parameter;
                end
                if (any(~indexFixParam ))
                    param(~indexFixParam) = parameter;
                end
            end
        end
        [TOUT,YOUT] = solver(@(t,x) rhs(t,x,param,input), time, state, odeset('RelTol', 1e-6, 'AbsTol', 1e-8, varargin{:}));
        if nargout == 1
            if length(time) == 1
                varargout{1} = YOUT(end,:)';
            else
                varargout{1} = YOUT';
            end
        end
        if nargout == 2
            varargout{1} = TOUT';
            varargout{2} = YOUT';
        end
    end
end
