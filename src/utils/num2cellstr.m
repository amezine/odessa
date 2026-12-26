function varargout = num2cellstr( num )
% NUM2CELLSTR Conversion from double to cell of strings
%
% See Also
%   iscellstr

varargout = textscan(sprintf('%d ',num),'%s');

end
