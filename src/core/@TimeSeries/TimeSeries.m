classdef TimeSeries < Data
    % TIMESERIES Construct TimeSeries Data object
    %   It's a handle version of the classic "timeseries" matlab class
    
    properties (Dependent)
        time             % Time sampling data
        data             % Time Series Data
    end
    
    properties
        label            % Names of variables
        hidden           % Hidden Data
    end
    
    properties (Access = protected)
        ts               % Valued Objects timeseries
    end
    
    properties (Hidden,Dependent)
        time_
        data_
        label_
        hidden_
    end
    
    events
        hiddenSet
        timeSet
        labelSet
        sampleSet
    end
    
    methods % Constructor
        function obj = TimeSeries(varargin)
            obj.ts = timeseries(varargin{:});
            if isempty(obj.label)
                obj.label = strcat(obj.name,'_',num2cellstr(1:size(obj.data,2)));
            end
        end
        function ts = timeseries(obj)
            ts = obj.ts;
        end
        function ts = copy(obj)
            for i = 1:numel(obj)
                ts(i) = TimeSeries(obj(i));
                ts(i).label_  = obj(i).label;
                ts(i).hidden_ = obj(i).hidden;
                ts(i).description_ = obj(i).description;
            end
        end
    end
    
    methods % Getter Setter
        function val = getName(obj)        ; val = obj.ts.Name  ; end
        function setName(obj,val)          ; obj.ts.Name = val  ; end
        function val = setName_(obj,val)   ; obj.ts.Name = val  ; end
        function setDefaultName(obj)       ; obj.ts.Name = 'ts' ; end
        
        function hidden = get.hidden_(obj) ; hidden = obj.hidden ; end
        function label  = get.label_(obj)  ; label = obj.label   ; end
        function data   = get.data_(obj)   ; data = obj.ts.Data  ; end
        function time   = get.time_(obj)   ; time = obj.ts.Time  ; end
        
        function data = get.data(obj)   ; data = obj.ts.Data   ; end
        function time = get.time(obj)   ; time = obj.ts.Time   ; end
        
        function set.hidden(obj,val)    ; obj.hidden  = val ; notify(obj,'hiddenSet'); end

        function set.label(obj,val)
            switch class(val)
                case 'char'
                    val = {val};
                case 'cell'
                    assert(iscellstr(val),'the label must be a cell of string');
                otherwise
                    error('the label must be a cell of string')
                    
            end
            obj.label   = val ;
            notify(obj,'labelSet') ;
        end
        
        function set.data(obj,val)      ; obj.ts.Data = val ; notify(obj,'dataSet' ) ; end
        function set.time(obj,val)      ; obj.ts.Time = val ; notify(obj,'timeSet' ) ; end
        
        function set.hidden_(obj,val)   ; obj.hidden = val  ; end
        function set.label_(obj,val)    ; obj.label   = val ; end
        function set.data_(obj,val)     ; obj.ts.Data = val ; end
        function set.time_(obj,val)     ; obj.ts.Time = val ; end
    end
    
    methods % Data Manipulation
        function tstool(obj,varargin)
            tstool(obj.ts);
        end
        function varargout = show(obj,varargin)
            if isempty(obj.hidden) ; return ; end
            
            if nargout > 0 ; obj = obj.copy; varargout{1} = obj; end
            
            for i = 1:2:nargin-1
                switch lower(varargin{i})
                    case 'label'
                        iHidden = strcmp(obj.label,varargin{i+1});
                        iHidden = find(iHidden);
                        iNaN    = isnan(obj.data(:,iHidden));
                        for k = 1:size(iNaN,2)
                            obj.data_(iNaN(:,k),iHidden(k)) = obj.hidden(iNaN(:,k),iHidden(k));
                            obj.hidden_(:,iHidden(k)) = NaN;
                        end
                    case 'time'
                        iHidden = ismember(obj.time,varargin{i+1});
                        iNaN    = isnan(obj.data(iHidden,:));
                        obj.data_(iHidden,iNaN) = obj.hidden(iHidden,iNaN);
                        obj.hidden_(ismember(obj.time,varargin{i+1}),:) = NaN;
                    case 'step'
                        iHidden = varargin{i+1};
                        iNaN    = isnan(obj.data(iHidden,:));
                        obj.data_(iHidden,iNaN) = obj.hidden(iHidden,iNaN);
                        obj.hidden_(iHidden,:) = NaN;
                    case 'all'
                        iNaN = isnan(obj.hidden);
                        obj.data(~iNaN) = obj.hidden(~iNaN);
                        obj.hidden_(:,:) = NaN;
                    otherwise
                        error('Odessa:TimeSeries','Invalid Option Name.');
                end
            end
            notification(obj,'hiddenSet','dataSet');
        end
        function varargout = hide(obj,varargin)
            % HIDE Occult a part of the data
            %   The function save the data internaly before replace data by
            %   NaN. User can hide data at specific time, label or step
            if nargout > 0 ; obj = obj.copy; varargout{1} = obj; end
            
            if isempty(obj.hidden)
                obj.hidden = NaN(size(obj.data));
            end
            for i = 1:2:nargin-1
                switch lower(varargin{i})
                    case 'label'
                        iHidden = strcmp(obj.label,varargin{i+1});
                        iHidden = find(iHidden);
                        iNaN    = isnan(obj.hidden(:,iHidden));
                        for k = 1:size(iNaN,2)
                            obj.hidden_(iNaN(:,k),iHidden(k)) = obj.data(iNaN(:,k),iHidden(k));
                            obj.data_(:,iHidden(k)) = NaN;
                        end
                    case 'time'
                        iHidden = ismember(obj.time,varargin{i+1});
                        iHidden = find(iHidden);
                        iNaN    = isnan(obj.hidden(iHidden,:));
                        for k = 1:size(iNaN,1)
                            obj.hidden_(iHidden(k),iNaN(k,:)) = obj.data(iHidden(k),iNaN(k,:));
                            obj.data_(iHidden(k),:) = NaN;
                        end
                    case 'step'
                        iHidden = varargin{i+1};
                        iNaN    = isnan(obj.hidden(iHidden,:));
                        obj.hidden_(iHidden,iNaN) = obj.data(iHidden,iNaN);
                        obj.data_(iHidden,:) = NaN;
                    case 'all'
                        iNaN = isnan(obj.data);
                        obj.hidden(~iNaN) = obj.data(~iNaN);
                        obj.data_(:,:) = NaN;
                    otherwise
                        error('Odessa:TimeSeries','Invalid Option Name.');
                end
            end
            notification(obj,'hiddenSet','dataSet');
        end
        function varargout = addsample(obj,varargin)
            if nargout == 1 ; obj = obj.copy ; varargout{1} = obj ; end
            try
                obj.ts = addsample(obj.ts,varargin{:});
            catch ME
                delete(obj);
                error(ME);
            end
            notify(obj,'sampleSet');
        end
        function varargout = resample(obj, varargin)
            if nargout == 1 ; obj = obj.copy ; varargout{1} = obj ; end
            try
                obj.ts = resample(obj.ts, varargin{:});
            catch ME
                delete(obj);
                error(ME);
            end
            notify(obj,'sampleSet');
        end
        function varargout = newsample(obj,varargin)
            tmp = obj.ts;
            obj.ts = timeseries(varargin{:});
            notify(obj,'dataSet');
            notify(obj,'timeSet');
        end
    end
    
    methods % Data Information
        function ts_max = max(varargin)
            if nargin == 1
                ts_max = max@timeseries(varargin{1});return
            elseif nargin == 3 && ischar(varargin{3})
                ts_max = max@timeseries(varargin{:});return
            elseif isnumeric(varargin{1})
                DataMax = max(varargin{1},varargin{2}.data);
                time = varargin{2}.time;
            else
                DataMax = max(varargin{1}.data,varargin{2});
                time = varargin{1}.time;
            end
            ts_max = TimeSeries(DataMax,time);
        end
        function ts_min = min(varargin)
            if nargin == 1
                ts_min = min@timeseries(varargin{1});return
            elseif ischar(varargin{3})
                ts_min = min@timeseries(varargin{:});return
            elseif isnumeric(varargin{1})
                DataMin = min(varargin{1},varargin{2}.data);
            elseif isnumeric(varargin{2})
                DataMin = min(varargin{1}.data,varargin{2});
            end
            ts_min = TimeSeries(DataMin);
        end
        function result = isnan(obj) ; result = isnan(obj.data) ; end
        
        function varargout = plot_(obj, varargin)
            if ishandle(obj)
                tmp = varargin{1};
                varargin(1) = {obj};
                obj = tmp;
            end
            
            h{numel(obj),1} = 0;
            if ~any(strcmp('Parent',varargin(1:2:end)))
                if not(isHold)
                    Parent = ui.axes(strcat('Time Series Plot :',{' '},{obj.name}));
                else
                    Parent(1:numel(obj)) = gca;
                end
                for i = 1:numel(obj)
                    h{i} = plot(obj(i).ts.time, obj(i).ts.data,...
                        'Parent'     , Parent(i)  ,...
                        'DisplayName', obj(i).label, varargin{:});
                    title(sprintf('Time Series Plot : %s',obj(i).name),'interpret','none');
                    xlabel(sprintf('Time (%s)',obj(i).ts.TimeInfo.Units));
                end
            else
                ip = find(strcmp('Parent',varargin(1:2:end)));
                varargin{ip+1} = axes(varargin{ip:ip+1});
                
                for i = 1:numel(obj)
                    h{i} = plot(obj(i).ts.time, obj(i).ts.data,...
                        'DisplayName', obj(i).label, varargin{:});
                    title(sprintf('Time Series Plot : %s',obj(i).name),'interpret','none');
                    xlabel(sprintf('Time (%s)',obj(i).ts.TimeInfo.Units));
                end
            end
            
                        
            if nargout > 0
                [varargout{1:nargout}] = h(1:nargout);
            end
            function status = isHold
                status = false;
                cf = get(0,'CurrentFigure');
                if ~isempty(cf) && ~isempty(get(cf,'Children'));
                    try
                        status = ishold(get(cf,'Children'));
                    end
                end
            end
        end
   
        
        function varargout = plot(obj, varargin)
            if ishandle(obj)
                tmp = varargin{1};
                varargin(1) = {obj};
                obj = tmp;
            end
            
            h{numel(obj),1} = 0;
            if ~any(strcmp('Parent',varargin(1:2:end)))
                if not(isHold)
                    Parent = ui.axes(strcat('Time Series Plot :',{' '},{obj.name}));
                else
                    Parent(1:numel(obj)) = gca;
                end
                for i = 1:numel(obj)
                    h{i} = plot(obj(i).ts.time, obj(i).ts.data,...
                        'Parent'     , Parent(i)  ,...
                        'DisplayName', obj(i).label,...
                        'DeleteFcn'  , @deletion, varargin{:});
                    title(sprintf('Time Series Plot : %s',obj(i).name),'interpret','none');
                    xlabel(sprintf('Time (%s)',obj(i).ts.TimeInfo.Units));
                end
            else
                ip = find(strcmp('Parent',varargin(1:2:end)));
                varargin{ip+1} = axes(varargin{ip:ip+1});
                
                for i = 1:numel(obj)
                    h{i} = plot(obj(i).ts.time, obj(i).ts.data,...
                        'DisplayName', obj(i).label,...
                        'DeleteFcn'  , @deletion, varargin{:});
                    title(sprintf('Time Series Plot : %s',obj(i).name),'interpret','none');
                    xlabel(sprintf('Time (%s)',obj(i).ts.TimeInfo.Units));
                end
            end
            
                        
            if nargout > 0
                [varargout{1:nargout}] = h(1:nargout);
            end
            
            listener(1,:) = addlistener(obj,'dataSet'  ,@updatePlot);
            listener(2,:) = addlistener(obj,'timeSet'  ,@updatePlot);
            listener(3,:) = addlistener(obj,'nameSet'  ,@updatePlot);
            listener(4,:) = addlistener(obj,'labelSet' ,@updatePlot);
            
            
            
            function updatePlot(src,evtData)
                index = src == obj;
                switch evtData.EventName
                    case 'dataSet'
                        for j = 1:size(h{index},1)
                            set(h{index}(j), 'Ydata', src.data(:,j), 'Xdata' ,src.time);
                        end
                    case 'timeSet'
                        set(h{index}, 'Xdata' ,src.time);
                    case 'labelSet'
                        for j = 1:size(h{index},1)
                            set(h{index}(j), 'DisplayName' ,src.label{j});
                        end
                    case 'nameSet'
                        set(get(Parent(index),'title') ,'String', sprintf('Time Series Plot : %s',obj(index).name));
                        set(get(Parent(index),'Parent'),'name'  , sprintf('Time Series Plot : %s',obj(index).name));
                end
            end
            function deletion(src,evtData)
                index = cellfun(@(fig) ismember(src,fig),h);
                delete(listener(:,index));
            end
            function status = isHold
                status = false;
                cf = get(0,'CurrentFigure');
                if ~isempty(cf) && ~isempty(get(cf,'Children'));
                    try
                        status = ishold(get(cf,'Children'));
                    end
                end
            end
        end
        
        function spy(obj,varargin)
            h = numel(obj);
            for it = 1:numel(obj)
                spy(~isnan(obj(it)'),varargin{:});
                h(it) = get(gca,'Children');
            end
            l = addlistener(obj,'hiddenSet',@replot);
            set(h,'deletefcn',@deletefcn);
            function replot(src, evtData)
                [j,i] = find(~isnan(src));
                set(h(src == obj),'Ydata',j);
                set(h(src == obj),'Xdata',i);
            end
            function deletefcn(src, evtData)
                delete(l(src ==  h));
            end
        end
    end
    
    methods(Hidden) % Arithmetical Operations
        function varargout = plus(ts1,ts2)
            if nargout == 0
                if isa(ts1,'TimeSeries')
                    obj = ts1;
                else
                    obj = ts2;
                end
            end
            [ts1,ts2] = convert(ts1,ts2);
            result = TimeSeries(plus(ts1,ts2));
            if nargout
                varargout = {result};
            else
                obj.data = result.data;
                delete(result)
            end
        end
        function varargout = power(ts1,ts2)
            if nargout == 0
                if isa(ts1,'TimeSeries')
                    obj = ts1;
                elseif isa(ts2,'TimeSeries')
                    obj = ts2;
                end
            end
            result = TimeSeries(power(ts1.data,ts2),ts1.time);
            if nargout
                varargout = {result};
            else
                obj.data = result.data;
                delete(result)
            end
        end
        function varargout = mpower(ts1,ts2)
            if nargout == 0
                if isa(ts1,'TimeSeries')
                    obj = ts1;
                elseif isa(ts2,'TimeSeries')
                    obj = ts2;
                end
            end
            result = TimeSeries(power(ts1.data,ts2),ts1.time);
            if nargout
                varargout = {result};
            else
                obj.data = result.data;
                delete(result)
            end
        end
        function varargout = mtimes(ts1,ts2)
            if nargout == 0
                if isa(ts1,'TimeSeries')
                    obj = ts1;
                elseif isa(ts2,'TimeSeries')
                    obj = ts2;
                end
            end
            [ts1,ts2] = convert(ts1,ts2);
            result = TimeSeries(mtimes(ts1,ts2));
            if nargout
                varargout = {result};
            else
                obj.data = result.data;
                delete(result)
            end
        end
        function varargout = times(ts1,ts2)
            if nargout == 0
                if isa(ts1,'TimeSeries')
                    obj = ts1;
                elseif isa(ts2,'TimeSeries')
                    obj = ts2;
                end
            end
            [ts1,ts2] = convert(ts1,ts2);
            result = TimeSeries(times(ts1,ts2));
            if nargout
                varargout = {result};
            else
                obj.data = result.data;
                delete(result)
            end
        end
        function varargout = minus(ts1,ts2)
            if nargout == 0
                if isa(ts1,'TimeSeries')
                    obj = ts1;
                elseif isa(ts2,'TimeSeries')
                    obj = ts2;
                end
            end
            [ts1,ts2] = convert(ts1,ts2);
            result = TimeSeries(minus(ts1,ts2));
            if nargout
                varargout = {result};
            else
                obj.data = result.data;
                delete(result)
            end
        end
        function varargout = ldivide(ts1,ts2)
            if nargout == 0
                if isa(ts1,'TimeSeries')
                    obj = ts1;
                elseif isa(ts2,'TimeSeries')
                    obj = ts2;
                end
            end
            [ts1,ts2] = convert(ts1,ts2);
            result = TimeSeries(ldivide(ts1,ts2));
            if nargout
                varargout = {result};
            else
                obj.data = result.data;
                delete(result)
            end
        end
        function varargout = rdivide(ts1,ts2)
            if nargout == 0
                if isa(ts1,'TimeSeries')
                    obj = ts1;
                elseif isa(ts2,'TimeSeries')
                    obj = ts2;
                end
            end
            [ts1,ts2] = convert(ts1,ts2);
            result = TimeSeries(rdivide(ts1,ts2));
            if nargout
                varargout = {result};
            else
                obj.data = result.data;
                delete(result)
            end
        end
        function varargout = mldivide(ts1,ts2)
            if nargout == 0
                if isa(ts1,'TimeSeries')
                    obj = ts1;
                elseif isa(ts2,'TimeSeries')
                    obj = ts2;
                end
            end
            [ts1,ts2] = convert(ts1,ts2);
            result = TimeSeries(mldivide(ts1,ts2));
            if nargout
                varargout = {result};
            else
                obj.data = result.data;
                delete(result)
            end
        end
        function varargout = mrdivide(ts1,ts2)
            if nargout == 0
                if isa(ts1,'TimeSeries')
                    obj = ts1;
                elseif isa(ts2,'TimeSeries')
                    obj = ts2;
                end
            end
            [ts1,ts2] = convert(ts1,ts2);
            result = TimeSeries(mrdivide(ts1,ts2));
            if nargout
                varargout = {result};
            else
                obj.data = result.data;
                delete(result)
            end
        end
    end
end
