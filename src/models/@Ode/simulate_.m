function varargout = simulate_(obj, varargin)
% SIMULATE Simulate the model and return the output
%
% Syntax
%   [time, y] = ode.SIMULATE(time, init, param, input)
%   [ts] = ode.SIMULATE(...)
%   ode.SIMULATE(...)
%
% Input Arguments
%   ode   | Ode    | Ordinary Differential Equation object
%   time  | double | Real vector of simulated points
%   init  | double | Initial State Value
%   param | double | Parameter Value
%   input | double | Input value
%
% See Also
%   Ode/simulate

if nargout == 0 && nargin > 0 && isa(varargin{1},'Data')
    data = varargin{1};
    varargin = varargin(2:end);
else
    data = [];
end

for i = 1:numel(obj)
    ode = obj(i);
    
    switch nargout
        case 0
            try
                [time,simulation] = ode.simulator(varargin{:});
            catch E
                if isempty(ode.simulator)
                    ode.write;
                    [time,simulation] = ode.simulator(varargin{:});
                else
                    error(E.message);
                end
            end
            if isempty(data)
                data = TimeSeries(simulation',time);
                ode.data = data;
                data.name  = ode.name;
                data.label = ode.listVariable;
                data.plot;
                tsv = timeseries(data);
                tsv.TimeInfo.Units = ode.time.unit;
            else
                data.data = simulation;
                data.time = time;
            end
            
            addlistener(ode,'nameSet',@rename);
        case 1
            try
                [time,simulation] = ode.simulator(varargin{:});
            catch E
                if isempty(ode.simulator)
                    ode.write;
                    [time,simulation] = ode.simulator(varargin{:});
                else
                    error(E.message);
                end
            end
            varargout{1}(i)   = TimeSeries(simulation',time);
            varargout{1}(i).name  = ode.name;
            varargout{1}(i).label = ode.listVariable;
        otherwise
            try
                [varargout{1:nargout}] = ode.simulator(varargin{:});
            catch E
                if isempty(ode.simulator)
                    ode.write;
                    [varargout{1:nargout}] = ode.simulator(varargin{:});
                else
                    error(E.message);
                end
            end
    end
    
end

    function rename(src,evtData)
        src.data.name = ode.name;
    end

end
