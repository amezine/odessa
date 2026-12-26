function varargout = write(obj,candidat)
% WRITE Create a function that simulate the model
%
% Syntax
%   obj.write()
%   obj.write(candidat)
%
% Input Argument
%   obj      | Ode   | Ordinary Differential Equation Model object
%   candidat | char  | Valid filename without extension
%
% See also
%   Ode.toMatlab | Ode.toC | Ode.writeMex

% File name creation
if nargin == 1
    defautFolder = userpath;
    defautFolder = fullfile(defautFolder(1:end-1),'odessa');
    [~,~] = mkdir(defautFolder);
    if isvarname(inputname(1))
        name = inputname(1);
    else
        name = genvarname(obj.name);
    end
    [path, functionName] = fileparts(genfilename(fullfile(defautFolder,[name '.m'])));
    file = [functionName '.m'];
    addpath(path);
else
    candidat = genfilename(candidat);
    [file,functionName] = obj.makeFile('m',candidat);
    if exist(functionName,'file') ==2 || exist(functionName,'file') ==3
        delete(which([functionName '.m']));
    end
end

% Function header
content = sprintf('function Output = %s(t,state,parameter,input) \n%s',functionName);
% Output preallocation
content = sprintf('%s\nOutput = zeros(size(state));\n',content);
% Write equations
content = sprintf('%s\n%s\n\nend',content,obj.toMatlab());

% Open the file
fid = fopen(file,'w');
fprintf(fid,content);
fclose(fid);
% Refresh function and file system path caches
rehash
% Memorize the file location
obj.path = fullfile(root(functionName),[functionName '.m']);

% Reference to the righandside of the ode
rhs           = str2func(functionName);
% Reference to the solver
solver        = @ode45;
% Reference to the simulator
obj.simulator = @solve;

default = get_default(obj);

if nargout
    varargout{1} = rhs;
end

    function varargout = solve(time,state,parameter,input,varargin)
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
        options = odeset('RelTol', 1e-6, 'AbsTol', 1e-8, varargin{:});
        [TOUT,YOUT] = solver(@(t,x) rhs(t, x, param, input), time, state, options);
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
