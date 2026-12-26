classdef (CaseInsensitiveProperties = true) UKF < Learner
    % UKF Unscented Kalman Filter Class
    %
    % UKF properties:
    %	alpha   - Determines the spread of the sigma points
    %	beta    - Higher order error scaling parameter
    %	kappa   - Scaling parameter
    %	predict - UKF prediction step
    %	update  - UKF update step
    %	smooth  - UKF smoothing step
    %
    % UKF Methods:
    %	UKF     - Construct Unscented Kalman Filter object
    %
    % Reference:
    %   The Unscented Kalman Filter for Nonlinear Estimation
    %   Eric A. Wan and Rudolph van der Merwe
    
    properties
        alpha  % Determines the spread of the sigma points (Default 1e-3)
        beta   % Higher order error scaling parameter      (Default    2)
        kappa  % Scaling parameter                         (Default    0)
    end
    
    properties
        predict % UKF prediction step                      (@ukf_predict1)
        update  % UKF update step                          (@ukf_update1)
        smooth  % UKF smoothing step                       ([])
    end
    
    methods % Constructor
        function obj = UKF(varargin)
            % UKF Construct Unscented Kalman Filter object
            %
            % Syntax:
            %   obj = UKF(alpha, beta, kappa, predict, update, smooth)
            [...
                obj.alpha  , ...
                obj.beta   , ...
                obj.kappa  , ...
                obj.predict, ...
                obj.update , ...
                obj.smooth , ...
                ] = argchk(varargin,...
                '-+alpha'  ,  0.5 ,...
                '-+beta'   ,  2.0 ,...
                '-+kappa'  ,   [] ,...
                '-+predict', @ukf_predict1,...
                '-+update' , @ukf_update1,...
                '-smooth'  , []);
        end
    end
    
    methods % Setter Getter
        function setDefaultName(obj)        ; obj.name_ = 'UKF'                            ; end
        function setDefaultDescription(obj) ; obj.description_ = 'Unscented Kalman Filter' ; end
    end
end
