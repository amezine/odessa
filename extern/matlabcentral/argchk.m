function varargout = argchk(args, varargin)
% ARGCHK Process function arguments, allowing args to be passed by
%   the user either as name/value pairs, or positionally, or both.
%
%   This function also provides optional enforcement of required inputs, and
%   optional type checking. Argument names must start with the '-'
%   character and not precede any positional arguments.
%
% Author
%   Matthew Dunham
%   University of British Columbia
%
% Syntax
%   [out1,out2,...,outN] = argchk(userArgs, '-name1', default1, '-name2', default2, '-nameN', defaultN);
%
% Note
%   The 'userArgs' input is a cell array and in normal usage is simply the
%   varargin cell array from the calling function. It contains 0 to N values
%   or 0 to N name/value pairs. It may also contain a combination of
%   positional and named arguments as long as no named argument precedes a
%   positional one.
%
% Enforcing required arguments
%   To ensure that certain arguments are passed in, (and error if not), add a
%   '*' character to the corresponding name as in
%
%   [out1,...] = argchk(userArgs,'*-name1',default1,...
%
%
%   Providing empty values, (e.g. {},[],'') for required arguments also
%   errors unless these were explicitly passed as named arguments.
%
% Type checking
%   To enforce that the input type, (class) is the same type as the default
%   value, add a '+' character to the corresponding name as in
%   [out1,...] = argchk(userArgs, '+-name1', default1,...)
%
%   '+' and '*' can be combined as in
%   [out1,...] = argchk(userArgs, '*+-name1', default1,...)
%
% Other considerations
%   If the user passes in arguments in positional mode, and uses [], {}, or
%   '' as place holders, the default values are used in their place. When the
%   user passes in values via name/value pairs, this behavior does not
%   occur; the explicit value the user specified, (even if [], {}, '') is
%   always used.
%
% Advanced
%   The programmer must specify the same number of output arguments as
%   possible input arguments, OR exactly one output. If exactly one output
%   is used, the outputs are all bundled into a single cell array and
%   returned with each arg value preceded by its name. This can be useful for
%   relaying some or all of the arguments to subsequent functions as is done
%   with the extractArgs function.
%
% Examples
%   These are all valid usages. Note that here the first and second arguments
%   are required and the types of the second and fourth arguments are
%   checked.
%
%   outerFunction(obj, '-first', 1, '-second', MvnDist(), '-third', 22, '-fourth', 10);
%   outerFunction(obj, '-fourth', 3, '-second', MvnDist(), '-first', 12);
%   outerFunction(obj, 1, MvnDist(), 3);
%   outerFunction(obj, 1, MvnDist(), 3, []);
%   outerFunction(obj, '-first', 1, '-second', DiscreteDist(), '-third', []);
%   outerFunction(obj, 1, MvnDist(), '-fourth', 10);
%
%   function [a,b,c,d] = outerFunction(obj,varargin)
%     [a,b,c,d] = argchk(varargin ,...
%     '*-first'       , []             ,...
%     '*+-second'     , MvnDist()      ,...
%     '-third'        , 18             ,...
%     '+-fourth'      , 23             );
%   end
%
% See Also
%   workbar

% Constants
PREFIX = '-';  % prefix that must precede the names of arguments.
REQ    = '*';  % require the argument
TYPE   = '+';  % check the type of the arg against the default type

% Extract Programmer Argument Names and Markers
names  = varargin(1:2:end);
maxNargs  = numel(names);
required  = cellfun(@(c) any(REQ  == c(1:min(3,end))),names);
typechk   = cellfun(@(c) any(TYPE == c(1:min(3,end))),names);

if numel(args) == 1 && isstruct(args{1})
    args = [strcat('-',fieldnames(args{1}))';struct2cell(args{1})'];
end

% Remove * and + Markers
names(required | typechk) = cellfuncell(@(c) c(c~=REQ & c~=TYPE), names(required | typechk));

% Set Default Values
defaults = varargin(2:2:end);
varargout = defaults;

% Find User Arg Names
NamesIDX = find(cellfun(@(c)ischar(c) && ~isempty(c) && c(1) == PREFIX,args));

% Extract Positional args
provided = false(1,maxNargs);
if isempty(NamesIDX)
    pargs = args;
elseif NamesIDX(1) == 1
    pargs = {};
else
    pargs = args(1:NamesIDX(1)-1);
end

% Check For Too Many Inputs
if numel(pargs) + numel(NamesIDX) > maxNargs ; throwAsCaller(MException('ARGchk:tooManyInputs',sprintf('You have specified %d too many arguments to the function',numel(pargs)+numel(NamesIDX)- maxNargs)));end
% Process Positional args
for i = 1:numel(pargs)
    % don't overwrite default value if positional arg is
    % empty, i.e. '',{},[]
    if ~isempty(args{i})
        provided(i) = true;
        if typechk(i) && ~isa(args{i},class(defaults{i})) ; throwAsCaller(MException('ARGchk:argWrongType',sprintf('Argument %d must be of type %s',i,class(defaults{i}))));  end
        varargout{i} = args{i};
    end
end

% Process Named args
ArgNames = args(NamesIDX);

[junk, Map] = ismember(lower(ArgNames), lower(names)); %#ok


% Error Check User args
if any(~Map)                ; throwAsCaller(MException('ARGchk:invalidArgNames',sprintf('The following argument names are invalid: %s',catString(ArgNames(Map == 0),' , ')))); end
if any(Map <= numel(pargs)) ; throwAsCaller(MException('ARGchk:bothPosAndName' ,sprintf('You cannot specify an argument positionally, and by name in the same function call.')));end

% Extract User Values
Values = args(NamesIDX + 1);

% Type Check User args
if any(typechk)
    for i = 1:numel(NamesIDX)
        if typechk(Map(i)) && ~isa(args{NamesIDX(i)+1},class(defaults{Map(i)}))
            throwAsCaller(MException('ARGchk:wrongType',sprintf('Argument %s must be of type %s',args{NamesIDX(i)},class(defaults{Map(i)}))));
        end
    end
end
varargout(Map) = Values;

% Check Required args
provided(Map) = true;
if any(~provided & required) ; throwAsCaller(MException('ARGchk:emptyVals',sprintf('The following required arguments were either not specified, or were given empty values:\n%s',catString(names(~provided & required))))); end

% Relay Mode
if nargout == 1 && (numel(varargin) > 2 || (numel(varargin) == 1 && isprefix('-',varargin{1})))
    varargout = {interweave(names,varargout)};
end

end

function s = catString(c,delim)
% CATSTRING
%   Converts a cell array of strings to a single string, (i.e. single-row
%   character array). The specified delimiter, delim, is added between each
%   entry. Include any spaces you want in delim. If delim is not specified,
%   ', ' is used instead. If c is already a string, it is just returned. If c
%   is empty, s = ''.
%
% Example
%   s = catString({'touch /tmp/foo';'touch /tmp foo2';'mkdir /tmp/test'},' && ')
%   s =
%   touch /tmp/foo && touch /tmp foo2 && mkdir /tmp/test

if nargin == 0; s = ''; return; end
if ischar(c)  ; s = c ; if strcmp(s,',') ; s = '' ; end ; return ; end
if isempty(c) ; s = ''; return ; end
if nargin < 2 ; delim = ',  '  ; end
s = '';

for i = 1:numel(c)
    s = [s rowvec(c{i}) rowvec(delim)];%#ok
end
s(end-numel(delim)+1:end) = [];
if strcmp(s,','),s = '';end

end

function out = cellfuncell(fun, C, varargin)
out = cellfun(fun, C, varargin{:},'UniformOutput',false);
end

function C = interweave(A,B)
% If A, B are two cell arrays of length N1, N2, C is a cell array of length
% N1 + N2 where where C(1) = A(1), C(2) = B(1), C(3) = A(2), C(4) = B(2), ... etc
% Note, C is always a row vector. If one cell array is longer than the
% other the remaining elements of the longer cell array are added to the
% end of C. A and B are first converted to column vectors.
A = cellfuncell(@(c) c(2:end),A);

if length(A) == length(B)
    C = [A;B];
    C = C(:)';
    return;
end

A = A(:);
B = B(:);
C = cell(length(A)+length(B),1);
counter = 1;
while true
    if ~isempty(A)
        C(counter) = A(1); A(1) = [];
        counter = counter + 1;
    end
    if ~isempty(B)
        C(counter) = B(1); B(1) = [];
        counter = counter + 1;
    end
    if isempty(A) && isempty(B)
        break;
    end
end

C = C';

end

function p = isprefix(short, long)
% ISPREFIX Tests if the first arg is a prefix of the second.
% The second arg may also be a cell array of strings, in which case, each
% is tested. CASE SENSITIVE!
%
% If the second argument is not a string, p = false, it does not error.
%
% Examples
%   isprefix('foo','foobar') % return 1
%   isprefix('test_',{'test_MvnDist','test_DiscreteDist','UnitTest'}) % return 1 1 0

if ischar(long)
    p = strncmp(long,short,length(short));
elseif iscell(long)
    p = cellfun(@(c)isprefix(short,c),long);
else
    p  = false;
end

end

function x = rowvec(x)
x = x(:)';
end

% Copyright (c) 2009, Matt Dunham. BSD 2-clause, full text in LICENSE.md.
