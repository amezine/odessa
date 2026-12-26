function build(obj,candidat)
% BUILD Convert right hand side of the obj into langage C.
%   And construct the a simulator using cvode solver
%
% Syntax
%   ode.build()
%   ode.build(candidat)
%
% Input Argument
%   ode      | Ode   | Ordinary Differential Equation Model object
%   candidat | char  | Valid filename without extension
%
% See also
%   Ode | Ode.write | Ode.toMatlab | Ode.toMex | genfilename | overwrite

% Create file for rhs of the ode

try
    if nargin == 1
        defautFolder = userpath;
        defautFolder = fullfile(defautFolder(1:end-1),'odessa');
        [~,~,~]  = mkdir(defautFolder);
        [path, functionName] = fileparts(genfilename(fullfile(defautFolder,[inputname(1) '_solver.' mexext])));
        addpath(path);
    else
        candidat = genfilename(candidat);
        path = fileparts(candidat);
        [~,functionName] = obj.makeFile('c',candidat);
        if exist(functionName,'file') == 2 || exist(functionName,'file') ==3
            delete(which([functionName '.' mexext]));
        end
    end
    
    % convert file to C language
    
    convertToC(obj);
    if exist([functionName '.' mexext]) == 3
        delete(fullfile(path,[functionName '.' mexext]));
    end
    
    verbose('Creating %s in %s .....',functionName,path);
    compileC(functionName,path);
    
    solver = str2func(functionName);
    
    obj.path = fullfile(root(functionName),[functionName '.' mexext]);
    addpath(fileparts(obj.path),'-begin');
    obj.simulator = @solve;
    
    default = get_default(obj);
    
catch %#ok
    if nargin == 1
        write(obj);
    else
        write(obj,candidat);
    end
end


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
