function mex(obj,filename)
% MEX Build a mexfunction from Function object
%
% Syntax
%   func.mex();
%
% Input Argument
%   func    | Function | Function object
%
% Output
%   produce a file
%
% See also
%   Function.toC


if nargin == 1 ; filename = inputname(1); end

filename = genfilename([filename '.c']);

% Include Libraries
content = sprintf('#include "mex.h"\n');
content = sprintf('%s#include "math.h"\n\n',content);

% Include C function
content = sprintf('%s%s\n\n',content,obj.toC);

% beginning of the mex function
content = sprintf('%svoid mexFunction(int nlhs,mxArray *plhs[],int nrhs,const mxArray *prhs[]) {\n\n',content);

OUTPUT      = Quantity('OUTPUT');
OUTPUT_NAME = OUTPUT.formula;
INPUT_NAME  = {obj.argin.formula};

obj = Equation(OUTPUT,obj);
type = arrayfun(@(x) class(x), [obj.argin.value], 'UniformOutput', false);

temp = [type;['*' OUTPUT.formula] INPUT_NAME];
csignature = sprintf('\t%s %s;\n ', temp{:});

temp = [INPUT_NAME;num2cell(0:length(INPUT_NAME)-1)];
getter = sprintf('\t%s = mxGetScalar(prhs[%d]);\n', temp{:});

temp = [{OUTPUT_NAME} INPUT_NAME{:}];
arguments = sprintf('%s,', temp{:});

content = sprintf('%s%s\n\n', content, csignature);
content = sprintf(['%s\tif (nrhs != %d) {\n'...
                    '\t\tmexErrMsgTxt("%d input required.");}\n'...
                    '\telse if (nlhs > 1) {\n'...
                    '\t\tmexErrMsgTxt("Too many output arguments.");\n'...
                    '\t}\n\n'], content, obj.nargin - 1, obj.nargin - 1);
content = sprintf('%s\n%s\n\n\tf(%s);\n', content, getter, arguments(1:end-1));
content = sprintf('%s\tplhs[0] = mxCreateDoubleMatrix((mwSize)%d,(mwSize)1,mxREAL);\n\n',content,1);
content = sprintf('%s\tOUTPUT = mxGetPr(plhs[0]);\n',content);
content = sprintf('%s\n};',content);

fid = fopen(filename, 'w');
fwrite(fid, content);
fclose(fid);

rehash;
mex(filename);

end
