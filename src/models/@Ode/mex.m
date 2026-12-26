function mex(obj,candidat)
% BUILD Convert right hand side of the obj into langage C.
%   And construct the a simulator using cvode solver
%
% Syntax
%   ode.mex()
%   ode.mex(candidat)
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
    [junk,junk]  = mkdir(defautFolder);
    [path, functionName] = fileparts(genfilename(fullfile(defautFolder,[inputname(1) '_rhs.' mexext])));
    file = [functionName '.c'];
    addpath(path);
else
    candidat = genfilename(candidat);
    [path,functionName] = fileparts(candidat);
    [file,functionName] = obj.makeFile(mexext,candidat);
    if exist(functionName,'file') == 2 || exist(functionName,'file') == 3
        delete(which([functionName '.' c]));
    end
end

% convert file to C language
fid = fopen(file,'w');
fprintf(fid,'%s\n',obj.toMex);
fclose(fid);

rehash;

mex(file);

% Reference to the righandside of the ode
rhs = str2func(functionName);
% Reference to the solver
solver        = @ode45;
% Reference to the simulator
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

    function varargout = solve(time,state,parameter,varargin)
        if nargin < 4 && ~isempty(obj.input)
            input = default_input_value;
        elseif isempty(obj.input)
            input = [];
        end
        
        if nargin < 2 || isempty(state)
            state = default_state_initial;
        end
        if nargin == 0
            time = [obj.time.sampling];
        end
        
        if isempty(obj.parameter)
            param = [];
        else
            indexFixParam = obj.parameter.isAssigned;
            if (any(indexFixParam))
                param(indexFixParam) = default_parameter_value;
            end
            if (any(~indexFixParam ))
                param(~indexFixParam) = parameter;
            end
        end
        [TOUT,YOUT] = solver(@(t,x) rhs(t,x,param,input),time,state,odeset('RelTol',1e-6,'AbsTol',1e-8,varargin{:}));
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
