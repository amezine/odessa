function varargout = plot(normal,varargin)

h(numel(normal)) = 0;

for i = 1:numel(normal)    
    if numel(normal(i).mean) == 1
        
        hold on
        if nargin == 1 || ischar(varargin{1})
            mu = normal(i).mean;
            sigma_square = normal(i).covariance;
            X = linspace(mu - 3*sqrt(sigma_square), mu + 3*sqrt(sigma_square), 128);
        else
            X = varargin{1};varargin = varargin(2:nargin-1);
        end
        h(i) = plot(X,density(normal(i),X),varargin{:});
    else
        if nargin == 1 || ischar(varargin{1})
            mu = normal(i).mean;
            SIGMA = normal(i).covariance;
            Q = chol(SIGMA);
            X1 = mu - 3 * [1 1] * Q;
            X2 = mu + 3 * [1 1] * Q;
            [X1,X2] = meshgrid(linspace(X1(1),X2(1),32)',linspace(X1(2),X2(2),32)');
            X = [X1(:) X2(:)];
        else
            X = varargin{1};varargin = varargin(2:nargin-1);
        end
        p = mvnpdf(X,mu,SIGMA);
        surf(X1,X2,reshape(p,32,32));
        shading interp
    end
end

hold off
ylabel('Probability');
if nargout == 1
    varargout{1} = h;
end

end
