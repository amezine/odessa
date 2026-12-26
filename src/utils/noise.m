function [ noiseSignal, covNoise ] = noise(signal,std1,std2)
% NOISE Add additive and/or multiplicative noise to a timeseries
%
% Syntax
%   [noiseSignal,covNoise] = noise(signal,std1)
%   [noiseSignal,covNoise] = noise(signal,std1,std2)
%   [noiseSignal,covNoise] = noise(signal,std1,std2,nonnegative)
%
% Description
%   [noiseSignal,covNoise] = noise(signal,std1,std2) add additive and
%   multiplicative noise to a timeseries and return covariance matrix
%   associated given the standard deviation of each composante of the noise
%   the new timeserie is calculated with the following formula:
%
%   v_noise = v + std1*epsilon1 + std2*epsilon2*v
%
%   where epsilon1 and epsilon2 are white noise
%
% Input Argument
%   signal      | N x T double | data without noise where T is the time dimension
%   std1        | double       | standard deviation of the additive noise (default 0)
%   std2        | double       | standard deviation of the multiplicative noise (default 0)
%
% Output Argument
%   noiseSignal | class(signal) | data with noise
%   covNoise    | cell          | covariance of the noise
%
% See Also
%   TimeSeries

if nargin == 0 ; help noise ; return ; end

if nargin < 3
    std2 = 0;
    if nargin < 2
        std1 = 0;
    end
end

NT = Size(signal);

if nargout == 0 && isa(signal,'Data')
    signal + std2.*randn(NT).*signal;
    signal + std1.*randn(NT);
    noiseSignal = signal;
    noiseSignal + (0./~isnan(signal.data));
else
    noiseSignal = signal + std1.*randn(NT) + std2.*randn(NT).*signal;
    noiseSignal = noiseSignal + (0./~isnan(signal));
end

if nargout && isa(signal,'Data')
    noiseSignal.label = signal.label;
    noiseSignal.name  = [signal.name ' + noise'];
    signal = signal.data;
end

if nargout == 2
    covNoise = mat2cell(std1^2 + (std2 * signal).^2,ones(1,NT(1)),NT(2));
    for i = 1:length(covNoise)
        covNoise{i}(isnan(covNoise{i})) = [];
    end
end


    function varargout = Size(varargin)
        if isa(varargin{1},'Data')
            varargin{1} = varargin{1}.data;
        end
        [varargout{1:nargout}] = size(varargin{:});
    end

end
