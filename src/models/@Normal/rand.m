function [ random ] = rand( normal, varargin )

mu = normal.mean;

if numel(mu) == 1
    sigma = sqrt(normal.covariance);
    random = mu + sigma * randn(varargin{:});
else
    SIGMA = chol(normal.covariance);
    random = repmat(mu,varargin{:}) + randn(varargin{:}) * SIGMA;
end

end
