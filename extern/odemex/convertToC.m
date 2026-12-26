function convertToC(ode, varargin)
% CONVERTTOC M-File to C-file RHS parser
%
% Syntax
%   convertToC(ode)
%   convertToC(ode, optionVal_1,..., , optionVal_N)
%   convertToC(ode, '-optionName_i', -optionVal_i)
%
% Input Arguments
%     ode | Ode | Ordinary Differential Equation object
%
% Optional Arguments
%   option 1 | integer | solver      (default 1)
%   option 2 | double  | blocksize   (default 5000)
%   option 3 | double  | maxerrfail  (default 1e5)
%   option 4 | double  | maxconvFail (default 1e8)
%   option 5 | double  | minstep     (default 1e-14)
%   option 6 | double  | maxstep     (default 1e9)
%   option 7 | boolean | nonnegative (default false)
%   option 8 | double  | fixedrange  (default 1)
%
% Author
%   J. Vanlier
%
% Contact
%   j.vanlier@tue.nl

[...
    solver     ,...
    blocksize  ,...
    maxerrfail ,...
    maxconvFail,...
    minstep    ,...    
    maxstep    ,...
    nonnegative,...
    fixedrange  ...
    ] = argchk(varargin,...
    '-solver'      ,1    ,...
    '-blocksize'   ,5000 ,...
    '-maxerrfail'  ,1e5  ,...
    '-maxconvFail' ,1e8  ,...
    '-minstep'     ,1e-14,...    
    '-maxstep'     ,1e9  ,...
    '-nonnegative' ,0    ,...
    '-fixedrange'  ,1);


% Basic input checking
states     = ode.listVariable;
parameters = ode.listParameter;
inputs     = ode.listInput;

N_STATES   = numel(states);
N_PARAMS   = numel(parameters);
N_INPUTS   = numel(inputs);

% Start declaring things we need
parserPath = fileparts(mfilename('fullpath'));
cOutput    = [parserPath '/outputC/model/dxdt.c'];
hOutput    = [parserPath '/outputC/model/dxdtDefs.h'];

% Start generating the right hand side file
cline = sprintf('#include "../dxdt.h"\n\n');

% Print RHS function header
if N_STATES > 0
    cline = sprintf('%sint rhs(realtype t,N_Vector y,N_Vector ydot,void *f_data) {\n\n\tstruct mData *data = (struct mData *) f_data;\n\n',cline);
end

% Print the list of parameters
if N_PARAMS > 0
    cline = sprintf(['%s\trealtype ' sprintf('%s,',parameters{1:end-1}) '%s;\n'],cline,parameters{end});
end

% Print the list of inputs
if N_INPUTS > 0
    cline = sprintf(['%s\n\trealtype ' sprintf('%s,',inputs{1:end-1}) '%s;\n'],cline,inputs{end});
end

% Fetch variables
cline = sprintf('%s\n\trealtype *state;',cline);
cline = sprintf('%s\n\trealtype *Output;\n',cline);
cline = sprintf('%s\n\tstate = NV_DATA_S(y);\n',cline);
cline = sprintf('%s\tOutput = NV_DATA_S(ydot);\n\n',cline);

% Print the rest of the file
for i = 1:N_PARAMS
    cline = sprintf('%s\t%s = data->p[%d];\n',cline,parameters{i},i-1);
end
cline = sprintf('%s\n',cline);

for i = 1:N_INPUTS
    cline = sprintf('%s\t%s = data->u[%d];\n',cline,inputs{i},i-1);
end
cline = sprintf('%s\n',cline);

cparam = C(ode.listParameter);
if N_PARAMS == 1
    cparam.dimension = 1;
end

cinput = C(inputs);
if N_INPUTS == 1
    cinput.dimension = 1;
end

Output = ode.eval(C('t'),C('state'),cparam,cinput);
for i = 1:N_STATES
    cline = sprintf('%s\tOutput[%d] = %s;\n',cline,i-1,Output(i).formula);
end

cline = sprintf('%s\n\t#ifdef NON_NEGATIVE\n\t\treturn',cline);

if max(nonnegative) == 1
    a = 1:N_STATES - 1;
    for a = a(nonnegative == 1)
        cline = sprintf('%s (state[%d] < 0.0f) || ',cline,a - 1);
    end
    if nonnegative(N_STATES) == 1
        cline = sprintf('%s (state[%d] < 0.0f)',cline,N_STATES - 1);
    end
else
    cline = sprintf('%s 0',cline);
end

cline = sprintf('%s;\n\t#else\n\t\treturn 0;\n\t#endif\n\n};\n',cline);

hline = sprintf(['\n'...
    '#define N_STATES      %d\n'...
    '#define N_PARAMS      %d\n'...
    '#define N_INPUTS      %d\n'...
    '#define SOLVER        %d\n'...
    '#define BLOCK_SIZE    %d\n'...
    '#define MAX_CONV_FAIL %d\n'...
    '#define MAX_STEPS     %d\n'...
    '#define MAX_ERRFAILS  %d\n'...
    '#define MIN_STEPSIZE  %.30f\n\n'],...
    N_STATES   ,...
    N_PARAMS   ,...
    N_INPUTS   ,...
    solver     ,...
    blocksize  ,...
    maxconvFail,...
    maxstep    ,...
    maxerrfail ,...
    minstep);

if max(nonnegative) == 1
    hline = sprintf('%s#define NON_NEGATIVE\n',hline);
end
if fixedrange == 1
    hline = sprintf('%s#define FIXEDRANGE\n',hline);
end

fid = fopen(cOutput,'w');
fprintf(fid,'%s\n',cline);
fclose(fid);

fid = fopen(hOutput,'w');
fprintf(fid,'%s\n',hline);
fclose(fid);
end

% Joep Vanlier,2011
%
% Licensing:
%   Copyright (C) 2009-2011 Joep Vanlier. All rights
%   reserved.
%
%   Contact:joep.vanlier@gmail.com
%
%   This file is part of the puaMAT.
%
%   puaMAT is free software: you can redistribute it
%   and/or modify it under the terms of the GNU General
%   Public License as published by the Free Software
%   Foundation,either version 3 of the License,or (at
%   your option) any later version.
%
%   puaMAT is distributed in the hope that it will be
%   useful,but WITHOUT ANY WARRANTY; without even the
%   implied warranty of MERCHANTABILITY or FITNESS FOR A
%   PARTICULAR PURPOSE.  See the GNU General Public
%   License for more details.
%
%   You should have received a copy of the GNU General
%   Public License along with puaMAT.  If not,see
%   http://www.gnu.org/licenses/
