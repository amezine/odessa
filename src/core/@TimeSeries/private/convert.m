function [ts1,ts2] = convert(ts1,ts2)
if (isnumeric(ts1) && numel(ts1) ~= 1) || (isnumeric(ts2) && numel(ts2) ~= 1)
    if isnumeric(ts1)
        ts1 = timeseries(ts1,ts2.time);
    else
        ts2 = timeseries(ts2,ts1.time);
    end
end
if isa(ts1,'TimeSeries')
    ts1 = timeseries(ts1);
end
if isa(ts2,'TimeSeries')
    ts2 = timeseries(ts2);
end
end
