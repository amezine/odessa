function [ data ] = simulate(distribution, varargin )

data = distribution.rand(varargin{:});

end
