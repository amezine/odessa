function writeMex(obj,candidat)
% WRITEMEX Convert right hand side of the obj into langage C.
%   And construct the a simulator using cvode solver
%
% Syntax
%   ode.writeMex()
%   ode.writeMex(candidat)
%
% Input Argument
%   ode      | Ode   | Ordinary Differential Equation Model object
%   candidat | char  | Valid filename without extension
%
% See also
%   Ode | Ode.write | Ode.toMatlab | Ode.toMex | genfilename | overwrite

% Create file for rhs of the ode
if nargin == 1
    defautFolder = userpath;
    defautFolder = fullfile(defautFolder(1:end-1),'odessa');
    [junk,junk]  = mkdir(defautFolder);%#ok
    [path, functionName] = fileparts(genfilename(fullfile(defautFolder,[inputname(1) '_solver.' mexext])));
    file = [functionName '.c'];
    addpath(path);
else
    candidat = genfilename(candidat);
    [path,functionName] = fileparts(candidat);
    file = [functionName '.c'];
    [file,functionName] = obj.makeFile('c',candidat);%#ok
    if exist(functionName,'file') == 2 || exist(functionName,'file') ==3
        delete(which([functionName '.' mexext]));
    end
end

% convert file to C language
convertToC(obj);
compileC(functionName,path);

solver = str2func(functionName);

obj.path = fullfile(root(functionName),[functionName '.' mexext]);
addpath(fileparts(obj.path),'-begin');
obj.simulator = @solve;

if isempty(obj.input)
    default_input_value     = [];
else
    default_input_value     = [obj.input.value];
end
if isempty(obj.state)
    default_state_initial   = [];
else
    default_state_initial   = [obj.state.initial];
end
if isempty(obj.parameter)
    indexFixParam           = [];
    default_parameter_value = [];
else
    indexFixParam           = obj.parameter.isAssigned;
    default_parameter_value = [obj.parameter(indexFixParam).value];
end


    function varargout = solve(time,state,parameter,input)
        if nargin < 4 && ~isempty(obj.input)
            input = default_input_value;
        elseif isempty(obj.input)
            input = [];
        end
        
        if nargin < 2 || isempty(state)
            state = default_state_initial;
        end
        
        if nargin == 0 || isempty(time)
            time = [obj.time.sampling];
        end
        
        if isempty(obj.parameter)
            param = [];
        else
            if (any(indexFixParam))
                param(indexFixParam) = default_parameter_value;
            end
            if (any(~indexFixParam ))
                param(~indexFixParam) = parameter;
            end
        end
        [varargout{1:nargout}] = solver(time,state,param,input,[1e-6 1e-8 100]);
    end
end
