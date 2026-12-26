function [P, X] = density(normal,X)

if numel(normal.mean) == 1 % univariate
    mu = normal.mean;
    sigma_square = normal.covariance;
    if nargin == 1
        X = linspace(mu - 3*sqrt(sigma_square), mu + 3*sqrt(sigma_square), 100);
    end
    P = normal.pdf(X);
else % multivariate
    MU = normal.mean;
    SIGMA = normal.covariance;
    if nargin == 1
        X = mvnrnd(MU,SIGMA,100);
    end
    P = mvnpdf(X, MU, SIGMA);
end
