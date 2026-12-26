function str = toMex(obj)
% TOMEX Return a string of the mexFunction that can be written in C
%   language in a c file to be compiled
%
% Syntax
%   str = ode.toMex();
%
% Input Argument
%   ode | Ode    | Ordinary Differential Equation object
%
% Output
%   str | String | string that contains mex content of the mex-function of the right of the Ode model
%
% See also 
%   Ode.toC | Ode.toMatlab | Ode.toTex

% Include Libraries
str = sprintf('#include "mex.h"\n');
str = sprintf('%s#include "math.h"\n\n',str);

str = sprintf('%sdouble mpower( double x, double y ) {return pow(fabs(x),y);};\n\n',str);

% write rhs of the ode
str = sprintf('%s%s\n\n',str,obj.toC());

% beginning of the mex function
str = sprintf('%svoid mexFunction(int nlhs,mxArray *plhs[],int nrhs,const mxArray *prhs[]) {\n\n',str);

str = sprintf('%s\tdouble *Output,*time,*state,*parameter,*input;\n\n',str);

str = sprintf(['%s\tif (nrhs!=4) {\n'...
                    '\t\tmexErrMsgTxt("four input required.");}\n'...
                    '\telse if (nlhs>1) {\n'...
                    '\t\tmexErrMsgTxt("Too many output arguments.");\n'...
                    '\t}\n\n'],str);

str = sprintf('%s\tplhs[0]   = mxCreateDoubleMatrix((mwSize)%d,(mwSize)1,mxREAL);\n\n',str,length(obj.listVariable));

str = sprintf('%s\tOutput    = mxGetPr(plhs[0]);\n',str);
str = sprintf('%s\ttime      = mxGetPr(prhs[0]);\n',str);
str = sprintf('%s\tstate     = mxGetPr(prhs[1]);\n',str);
str = sprintf('%s\tparameter = mxGetPr(prhs[2]);\n',str);
str = sprintf('%s\tinput     = mxGetPr(prhs[3]);\n',str);

str = sprintf('%s\n\trhs(Output,time,state,parameter,input);\n',str);
str = sprintf('%s\n};',str);

end
