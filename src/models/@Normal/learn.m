function learn(normal,data)

if nargin
    normal.mean = mean(data);
    normal.covariance = cov(data);
else
    normal.mean = mean(normal.data);
    normal.covariance = cov(normal.data);
end

end
