% SET
%   modify property of algorithm
%
% Syntax
%   set(algo, '-PropertyName1', PropertyValue1,..., 'PropertyNameN', PropertyValueN)
%   struct = set(algo,...)
%   set(algo)
%
% See Also
%   uiset

function setting = set(algo, varargin)

if nargout == 0 &&  nargin > 1
    for i = 1:2:nargin-1
        algo.(varargin{i}) = varargin{i+1};
    end
    return
end

% Print out possible values of properties.
if (nargin == 1) && (nargout == 0)
    fprintf('           alpha: [ positive scalar {%d} ]\n'          , algo.alpha   );
    fprintf('            beta: [ positive scalar {%d} ]\n'          , algo.beta    );
    fprintf('           kappa: [ positive scalar {%d} ]\n'          , algo.kappa   );
    fprintf('         predict: [ function_handle {@%s} ]\n'          , char(algo.predict) );
    fprintf('          update: [ function_handle {@%s} ]\n'          , char(algo.update)  );
    fprintf('\n');
    return;
end

if (nargin == 1) && (nargout == 1)
    Properties = {
        'alpha'     ; algo.alpha
        'beta'      ; algo.beta
        'kappa'     ; algo.kappa
        'predict'   ; algo.predict
        'update'    ; algo.update
        'smooth'    ; algo.smooth
        };
    setting = struct(Properties{:});
end

end
