function y = pdf(normal,x)

mu    = normal.mean;
sigma = sqrt(normal.covariance);

y = exp(-0.5 * ((x - mu)./sigma).^2) ./ (sqrt(2*pi) .* sigma);

end
