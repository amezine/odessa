function func = function_handle(quantity)

% FUNCTION_HANDLE Construct function_handle from Function object
%
% Syntax
%   func = expression.FUNCTION_HANDLE()
%
% Input
%   expression | Expression | Expression object
%
% Output
%   func | function_handle | function_handle object
%
% Example
%   % Create Quantity object
%   parameters a b
%   f1 = a + b;
%   f2 = a ^ b;
%
%   % Create a function handle from one quantity
%   g1 = f1.function_handle();
%   g1(2,3)
%
%   % Create a function handle from several quantity
%   g = function_handle([f1 f2;f2 f1])
%   cellfun(@(x) x(2,3),g)
%
% See Also
%   function_handle

func = cell(size(quantity));
for  i = 1:numel(quantity)
    qi = quantity(i);
    var = symvar(qi);
    
    switch length(var)
        case 0
            str = sprintf('@() %s',qi.formula);
        case 1
            str = sprintf('@(%s) %s', var{1}, qi.formula);
        otherwise
            str = sprintf('@(%s) %s',[var{1} sprintf(',%s', var{2:end})], qi.formula);
    end
    
    func{i} = str2func(str);
end

if numel(func) == 1
    func = func{1};
end

end
