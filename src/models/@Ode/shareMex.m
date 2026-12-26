function shareMex(obj)
% SHAREMEX Share the mex solver with other copy of an Ode object
%
% Syntax
%   ode.writeMex()
%   ode.writeMex(filename)
%
% Input Argument
%   ode      | Ode   | Ordinary Differential Equation Model object
%   filename | char  | Valid filename without extension
%
% See also
%   Ode.write | Ode.toMatlab | Ode.toMex | genfilename | overwrite

% create file for rhs of the ode

if numel(obj) > 1
    shareMex(obj(1));
    set(obj(2:end), 'path', obj(1).path);
    for i = 2:numel(obj)
        shareMex(obj(i));
    end
    return;
end

if ~(ismcc||isdeployed) && isempty(obj.path)
    obj.writeMex();
    return
end

[~,functionName,ext] = fileparts(obj.path);

if  ~(ismcc||isdeployed) && ( (exist(obj.path,'file') ~= 3) || ~strcmp(ext,['.' mexext]))
    % If the file doesn't exist or is not compatible with the architecture, recreate it.
    obj.writeMex;
    return
end

solver = str2func(functionName);

obj.simulator = @solve;

default = get_default(obj);


    function varargout = solve(time,state,parameter,input)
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
end
