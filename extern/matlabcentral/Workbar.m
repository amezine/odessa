function varargout = Workbar( label, varargin )
% WORKBAR Add, remove or update an entry on the Workbar
%
% Syntax
%   Workbar(LABEL,VALUE)
%   Workbar(LABEL,COMMAND,VALUE,...)
%   cancel = Workbar(LABEL,VALUE)
%   Workbar('CLOSEALL')
%
% Description
%   Workbar(LABEL,VALUE) adds a Workbar for the specified label, or
%   if it already exists updates the value. LABEL must be a string and
%   VALUE a number between zero and one or the string 'Close' to remove the
%   entry Setting value equal to 0 or 'Reset' will cause the progress bar
%   to reset and the time estimate to be re-initialised.
%
%   Workbar(LABEL,COMMAND,VALUE,...) passes one or more command/value
%   pairs for changing the named Workbar entry. Possible commands include:
%   'Value'       Set the value of the named Workbar entry. The
%                 corresponding value must be a number between 0 and 1.
%   'Increment'   Increment the value of the named Workbar entry. The
%                 corresponding value must be a number between 0 and 1.
%   'Color'       Change the color of the named Workbar entry. The
%                 value must be an RGB triple, e.g. [0.1 0.2 0.3], or a
%                 single-character color name, e.g. 'r', 'b', 'm'.
%   'Reset'       Set the named Workbar entry back to zero and reset its
%                 timer. No value need be specified.
%   'CanCancel'   [on|off] should a "cancel" button be shown for this bar
%                 (default 'off').
%   'CancelFcn'   Function to call in the event that the user cancels.
%   'ResetCancel' Reset the "cancelled" flag for an entry (ie. if you
%                 decide not to cancel).
%   'Close'       Remove the named Workbar entry.
%   'Busy'        Puts this Workbar in "busy mode" where a small bar
%                 bounces back and forth. Return to normal progress display
%                 using the 'Reset' command.
%
%   cancel = Workbar(LABEL,VALUE) also returns whether the user has
%   clicked the "cancel" button for this entry (true or false). Two
%   mechanisms are provided for cancelling an entry if the 'CanCancel'
%   setting is 'on'. The first is just to check the return argument and if
%   it is true abort the task. The second is to set a 'CancelFcn' that is
%   called when the user clicks the cancel button, much as is done for
%   MATLAB's built-in Workbar. In either case, you can use the
%   'ResetCancel' command if you don't want to cancel afterall.
%
%   Workbar('CLOSEALL') closes the Workbar window.
%
% Example1
%   Workbar( 'CloseAll' );
%   Workbar( 'Task 1', 0 );
%   Workbar( 'Task 2', 0.5, 'Color', 'b' );
%   Workbar( 'Task 3', 'Busy');
%   Workbar( 'Task 1', 'Value', 0.1 );
%   Workbar( 'Task 2', 'Increment', 0.2 );
%   Workbar( 'Task 3', 'Reset' );
%   Workbar( 'Task 3', 'Value', 0.3 );
%   Workbar( 'Task 2', 'Close' );
%   Workbar( 'Task 3', 'Close' );
%   Workbar( 'Task 1', 'Close' );
%
% Example 2
%   Workbar( 'Task 1', 0, 'CancelFcn', @(a,b) disp( ['Cancel ',a] ) );
%   for ii=1:100
%      abort = Workbar( 'Task 1', ii/100 );
%      if abort
%         break
%      else
%         pause( 1 )
%      end
%   end
%   Workbar( 'Task 1', 'Close' )
%
% Example 3
%   Workbar( 'CloseAll' );
%   Workbar( 'Red...',    7/7, 'Color', [0.8 0.0 0.1] );
%   Workbar( 'Orange...', 6/7, 'Color', [1.0 0.4 0.0] );
%   Workbar( 'Yellow...', 5/7, 'Color', [0.9 0.8 0.2] );
%   Workbar( 'Green...',  4/7, 'Color', [0.2 0.9 0.3] );
%   Workbar( 'Blue...',   3/7, 'Color', 'steelblue' );
%   Workbar( 'Indigo...', 2/7, 'Color', 'purple' );
%   Workbar( 'Violet...', 1/7, 'Color', 'orchid' );
%
% Author
%   Ben Tordoff
%
% Thanks
%   Thanks to Jesse Hopkins for suggesting the "busy" mode.
%
% See Also
%   waitbar | verbose | uipref

persistent disabled

if disabled
    if nargout ;  varargout{1} = false ; end ; return;
elseif isempty(disabled)
    if ispref('Odessa','Workbar')
        enable = getpref('Odessa','Workbar');
        disabled = not(enable);
        if nargout ;  varargout{1} = false; end
        if disabled ; return ; end
    else
        disabled = true;
        addpref('Odessa','Workbar',true);
        if nargout ;  varargout{1} = false; end ; return;
    end
end

persistent figh;

% Try to get hold of the figure
if isempty( figh ) || ~ishandle( figh )
    figh = findall( 0, 'Type', 'figure', 'Tag', 'Workbar:Figure' );
    if nargin == 2 && isequal(varargin{1},1)
        if nargout ;  varargout{1} = false; end ; return;
    elseif isempty(figh)
        figh = iCreateFig();
    else
        figh = handle( figh(1) );
    end
end

% Check for close all and stop early
if any( strcmpi( label, {'CLOSEALL','CLOSE ALL'} ) )
    iDeleteFigure(figh);
    return;
end

% Make sure we're on-screen
if ~strcmpi( figh.Visible, 'on' )
    figh.Visible = 'on';
    pause(0.1);
    frame = get(figh,'JavaFrame');
    frame.fHG1Client.getWindow.setAlwaysOnTop(true);
end

% Get the list of entries and see if this one already exists
entries = getappdata( figh, 'ProgressEntries' );
if isempty(entries)
    idx = [];
else
    idx = find( strcmp( label, {entries.Label} ), 1, 'first' );
end

% If it doesn't exist, create it
needs_redraw = false;
entry_added = isempty(idx);
if entry_added
    % Create a new entry
    bgcol = getappdata( figh, 'DefaultProgressBarBackgroundColor' );
    defbarcolor = getappdata( figh, 'DefaultProgressBarColor' );
    if nargin > 2
        [defbarcolor,bgcol] = argchk({struct(varargin{2:end})},'-color',defbarcolor,'-bgcolor',bgcol);
    end
    entries = iAddEntry( figh, entries, label, 0, defbarcolor, bgcol );
    idx = numel( entries );
    if nargout
        entries(idx).CancelFcn = @(varargin) [];
        entries(idx).CanCancel = true;
        needs_redraw = true;
    end
end

% Check if the user requested a cancel
if nargout
    varargout{1} = entries(idx).Cancel;
    if varargout{1}
        entries(idx).Cancel = false;
    end
end

% Parse the inputs. We shortcut the most common case as an efficiency
force_update = false;
if nargin == 2 && isnumeric( varargin{1} )
    if varargin{1} == 1
        if idx == 1
            Workbar(entries(idx).Label,'close');return
        else
            Workbar(entries(idx).Label,'reset');return
        end
    end
    entries(idx).LastValue = entries(idx).Value;
    entries(idx).Value = max( 0, min( 1, varargin{1} ) );
    entries(idx).Busy = false;
    needs_update = true;
else
    [params,values] = iParseInputs( varargin{:} );
    
    needs_update = false;
    for ii = 1:numel( params )
        switch upper( params{ii} )
            case 'BUSY'
                entries(idx).Busy = true;
                needs_update = true;
                myTimer = getappdata( figh, 'BusyTimer' );
                if strcmpi(myTimer.Running,'off')
                    start(myTimer);
                end
            case 'VALUE'
                entries(idx).LastValue = entries(idx).Value;
                entries(idx).Value = max( 0, min( 1, values{ii} ) );
                entries(idx).Busy = false;
                needs_update = true;
                if nargout == 1
                    entries(idx).CancelFcn = @(varargin) [];
                    entries(idx).CanCancel = true;
                    needs_redraw = true;
                end
            case {'INC','INCREMENT'}
                entries(idx).LastValue = entries(idx).Value;
                entries(idx).Value = max( 0, min( 1, entries(idx).Value + values{ii} ) );
                entries(idx).Busy = false;
                needs_update = true;
            case {'CANCANCEL'}
                entries(idx).CanCancel = strcmpi( values{ii}, 'on' );
                needs_redraw = true;
            case {'CANCELFCN'}
                entries(idx).CancelFcn = values{ii};
                if ~entries(idx).CanCancel
                    entries(idx).CanCancel = true;
                end
                needs_redraw = true;
            case {'CLOSE','DONE'}
                if ~isempty(idx)
                    % Remove the selected entry
                    if entries(idx).Busy
                        myTimer = getappdata( figh, 'BusyTimer' );
                        if strcmpi(myTimer.Running,'on')
                            stop(myTimer);
                        end
                    end
                    entries = iDeleteEntry( entries, idx );
                end
                % With the window closed, there's nothing else to do
                if isempty( entries ) ; iDeleteFigure( figh ); return ; end
                needs_redraw = true;
                % We can't continue after clearing the entry, so jump out
                break;
            otherwise
                continue;
        end
    end
end


% Now work out what to update/redraw
if needs_redraw
    setappdata( figh, 'ProgressEntries', entries );
    iRedraw( figh );
    % NB: Redraw includes updating all bars, so never need to do both
elseif needs_update
    [entries(idx),needs_redraw] = iUpdateEntry( entries(idx), force_update );
    setappdata( figh, 'ProgressEntries', entries );
    % NB: if anything was updated onscreen, "needs_redraw" is now true.
end
if entry_added || needs_redraw
    % If the shape or size has changed, do a full redraw, including events
    drawnow();
end

end

function [params, values] = iParseInputs( varargin )
% Parse the input arguments, extracting a list of commands and values
idx = 1;
params = {};
values = {};
if nargin==0
    return;
end
if isnumeric( varargin{1} )
    params{idx} = 'Value';
    values{idx} = varargin{1};
    idx = idx + 1;
end

while idx <= nargin
    param = varargin{idx};
    if ~ischar( param )
        error( 'Workbar:BadSyntax', 'Additional properties must be supplied as property-value pairs' );
    end
    params{end+1,1} = param; %#ok<AGROW>
    values{end+1,1} = [];    %#ok<AGROW>
    switch upper( param )
        case {'DONE','CLOSE'}
            % No value needed, and stop
            break;
        case {'BUSY'}
            % No value needed but parsing should continue
            idx = idx + 1;
        case {'RESET','ZERO','SHOW'}
            % All equivalent to saying ('Value', 0)
            params{end} = 'Value';
            values{end} = 0;
            idx = idx + 1;
        otherwise
            if idx==nargin
                error( 'Workbar:BadSyntax', 'Additional properties must be supplied as property-value pairs' );
            end
            values{end,1} = varargin{idx+1};
            idx = idx + 2;
    end
end
if isempty( params )
    error( 'Workbar:BadSyntax', 'Must specify a value or a command' );
end
end

function fobj = iCreateFig()
% Create the progress bar group window
bgcol = get(0,'DefaultUIControlBackgroundColor');
f = figure(...
    'Name'            , 'Progress', ...
    'Tag'             , 'Workbar:Figure', ...
    'Color'           , bgcol, ...
    'MenuBar', 'none' , ...
    'ToolBar', 'none' , ...
    'HandleVisibility', 'off', ...
    'IntegerHandle'   , 'off', ...
    'Visible'         , 'off', ...
    'WindowStyle'     ,'normal',...
    'NumberTitle'     , 'off' );
% Resize
fobj = handle( f );
fobj.Position(3:4) = [360 42];
setappdata( fobj, 'ProgressEntries', [] );
% Make sure we have the image
defbarcolor = [0.8 0.0 0.1];
barbgcol = uint8( 255*0.75*bgcol );
setappdata( fobj, 'DefaultProgressBarBackgroundColor', barbgcol );
setappdata( fobj, 'DefaultProgressBarColor', defbarcolor );
setappdata( fobj, 'DefaultProgressBarSize', [350 16] );
% Create the timer to use for "Busy" mode, being sure to delete any
% existing ones
delete( timerfind('Tag', 'WorkbarTimer') );
myTimer = timer( ...
    'TimerFcn'      , @(src,evt) iTimerFcn(f), ...
    'Period'        , 0.01, ...
    'ExecutionMode' , 'FixedRate', ...
    'Tag', 'WorkbarTimer' );
set(myTimer, 'ErrorFcn', @(src,evt) iDeleteTimer(myTimer));
setappdata( fobj, 'BusyTimer', myTimer );

% Setup the resize function after we've finished setting up the figure to
% avoid excessive redraws
fobj.ResizeFcn       = @iRedraw;
fobj.CloseRequestFcn = @iCloseFigure;

end

function iDeleteTimer(src,evt)

end

function cdata = iMakeColors( baseColor, height )
% Creates a shiny bar from a single base color
lightColor = [1 1 1];
badColorErrorID = 'Workbar:BadColor';
badColorErrorMsg = 'Colors must be a three element vector [R G B] or a single character (''r'', ''g'' etc.)';

if ischar(baseColor)
    baseColor = rgb(baseColor);
else
    if numel(baseColor) ~= 3
        error( badColorErrorID, badColorErrorMsg );
    end
    if isa( baseColor, 'uint8' )
        baseColor = double( baseColor ) / 255;
    elseif isa( baseColor, 'double' )
        if any(baseColor>1) || any(baseColor<0)
            error( 'Workbar:BadColorValue', 'Color values must be in the range 0 to 1 inclusive.' );
        end
    else
        error( badColorErrorID, badColorErrorMsg );
    end
end

% By this point we should have a double precision 3-element vector.
cols = repmat( baseColor, [height, 1] );

breaks = max( 1, round( height * [1 25 50 75 88 100] / 100 ) );
cols(breaks(1),:) = 0.6*baseColor;
cols(breaks(2),:) = lightColor - 0.4*(lightColor-baseColor);
cols(breaks(3),:) = baseColor;
cols(breaks(4),:) = min( baseColor*1.2, 1.0 );
cols(breaks(5),:) = min( baseColor*1.4, 0.95 ) + 0.05;
cols(breaks(6),:) = min( baseColor*1.6, 0.9 ) + 0.1;

y = 1:height;
cols(:,1) = max( 0, min( 1, interp1( breaks, cols(breaks,1), y, 'pchip' ) ) );
cols(:,2) = max( 0, min( 1, interp1( breaks, cols(breaks,2), y, 'pchip' ) ) );
cols(:,3) = max( 0, min( 1, interp1( breaks, cols(breaks,3), y, 'pchip' ) ) );
cdata = uint8( 255 * cat( 3, cols(:,1), cols(:,2), cols(:,3) ) );
end

function cdata = iMakeBackground(color, height)
% Creates a shaded background
if isa(color, 'uint8')
    color = double(color)/255;
end

ratio = 1 - exp(-0.5-2*(1:height)/height)';
cdata = uint8(255*cat(3, color(1)*ratio, color(2)*ratio, color(3)*ratio ) );
end

function entries = iAddEntry( parent, entries, label, value, color, bgcolor )
% Add a new entry to the progress bar

% Create bar coloring
psize = getappdata( parent, 'DefaultProgressBarSize' );
cdata = iMakeColors( color, 16 );
% Create background image
barcdata = iMakeBackground( bgcolor, psize(2) );

% Work out the size in advance
labeltext = uicontrol(...
    'Style'              , 'Text',...
    'String'             , label ,...
    'Parent'             , parent,...
    'HorizontalAlignment', 'Left' );
etatext = uicontrol(...
    'Style'              , 'Text',...
    'String'             , ''    ,...
    'Parent'             , parent,...
    'HorizontalAlignment', 'Right' );
progresswidget = uicontrol(...
    'Style'              , 'Checkbox' , ...
    'String'             , ''         , ...
    'Parent'             , parent     , ...
    'Position'           , [5 5 psize], ...
    'CData', barcdata );
cancelwidget = uicontrol(...
    'Style'     , 'PushButton'   ,...
    'String'    , ''             ,...
    'FontWeight', 'Bold'         ,...
    'Parent'    , parent         ,...
    'Position'  , [5 5 16 16]    ,...
    'CData'     , iMakeStop( 8 ), ...
    'Callback'  , @(src,evt) iCancelEntry( src, label ), ...
    'Visible'   , 'off' );
pausewidget = uicontrol(...
    'Style'     , 'PushButton'   ,...
    'String'    , ''             ,...
    'FontWeight', 'Bold'         ,...
    'Parent'    , parent         ,...
    'Position'  , [5 5 16 16]    ,...
    'CData'     , iMakePause( 8 ), ...
    'Callback'  , @(src,evt) iPauseEntry( src, label ), ...
    'Visible'   , 'on' );
resumewidget = uicontrol(...
    'Style'     , 'PushButton'   ,...
    'String'    , ''             ,...
    'FontWeight', 'Bold'         ,...
    'Parent'    , parent         ,...
    'Position'  , [5 5 16 16]    ,...
    'CData'     , iMakePlay( 8 ), ...
    'Callback'  , @(src,evt) iResumeEntry( src, label ), ...
    'Visible'   , 'off' );

mypanel = uipanel( 'Parent', parent, 'Units', 'Pixels' );

newentry = struct(...
    'Label'          , label         ,...
    'Value'          , value         ,...
    'LastValue'      , inf           ,...
    'Created'        , tic()         ,...
    'LabelText'      , labeltext     ,...
    'ETAText'        , etatext       ,...
    'ETAString'      , ''            ,...
    'Progress'       , progresswidget,...
    'ProgressSize'   , psize         ,...
    'Panel'          , mypanel       ,...
    'BarCData'       , barcdata      ,...
    'CData'          , cdata         ,...
    'BackgroundCData', barcdata      ,...
    'CanCancel'      , false         ,...
    'CancelFcn'      , []            ,...
    'CancelButton'   , cancelwidget  ,...
    'PauseButton'    , pausewidget   ,...
    'ResumeButton'   , resumewidget  ,...
    'Cancel'         , false         ,...
    'Busy'           , false);
if isempty( entries )
    entries = newentry;
else
    entries = [entries;newentry];
end
% Store in figure before the redraw
setappdata( parent, 'ProgressEntries', entries );
if strcmpi( get( parent, 'Visible' ), 'on' )
    iRedraw( parent, [] );
else
    set( parent, 'Visible', 'on' );
end
end

function entries = iDeleteEntry( entries, idx )
delete( entries(idx).LabelText );
delete( entries(idx).ETAText );
delete( entries(idx).CancelButton );
delete( entries(idx).Progress );
delete( entries(idx).Panel );
entries(idx,:) = [];
end

function entries = iCancelEntry( src, name )

figh = ancestor( src, 'figure' );

entries = getappdata( figh, 'ProgressEntries' );

if isempty(entries) ; return ; end % The entries have been lost - nothing can be done.

idx = find(strcmp(name,{entries.Label}),1,'first');

% Set the cancel flag so that the user is told on next update
entries(idx).Cancel = true;
setappdata( figh, 'ProgressEntries', entries );

% If a user function is supplied, call it
if ~isempty( entries(idx).CancelFcn )
    feval( entries(idx).CancelFcn, name, 'Cancelled' );
end

end

function entries = iResumeEntry( src, name )
global ENTRY_VALUE_PAUSE ENTRY_STATUS_BUSY
figh = ancestor( src, 'figure' );
entries = getappdata( figh, 'ProgressEntries' );
if not(ENTRY_STATUS_BUSY)
    Workbar(entries(end).Label,ENTRY_VALUE_PAUSE);
end
set(entries(end).PauseButton,'Visible','on');
set(entries(end).ResumeButton,'Visible','off');
end

function entries = iPauseEntry( src, name )
global ENTRY_VALUE_PAUSE ENTRY_STATUS_BUSY
figh = ancestor( src, 'figure' );
entries = getappdata( figh, 'ProgressEntries' );
ENTRY_VALUE_PAUSE = entries(end).Value;
ENTRY_STATUS_BUSY = entries(end).Busy;
Workbar(entries(end).Label,'busy');
set(entries(end).ResumeButton,'Visible','on');
set(entries(end).PauseButton,'Visible','off');
waitfor(entries(end).ResumeButton,'Visible','off');

end

function [entry,updated] = iUpdateEntry( entry, force )
% Update one progress bar

% Deal with busy entries separately
if entry.Busy
    entry = iUpdateBusyEntry(entry);
    updated = true;
    return;
end

% Some constants
marker_weight = 0.8;

% Check if the label needs updating
updated = force;
val = entry.Value;
lastval = entry.LastValue;

% Now update the bar
psize = entry.ProgressSize;
filled = max( 1, round( val*psize(1) ) );
lastfilled = max( 1, round( lastval*psize(1) ) );

% We do some careful checking so that we only redraw what we have to. This
% makes a small speed difference, but every little helps!
if force || (filled<lastfilled)
    % Create the bar background
    startIdx = 1;
    bgim = entry.BackgroundCData(:,ones( 1, psize(1)-filled ),:);
    barim = iMakeBarImage(entry.CData, startIdx, filled);
    progresscdata = [barim,bgim];
    
    % Add light/shadow around the markers
    markers = round( (0.1:0.1:val)*psize(1) );
    markers(markers<startIdx | markers>(filled-2)) = [];
    highlight = [marker_weight*entry.CData, 255 - marker_weight*(255-entry.CData)];
    for ii=1:numel( markers )
        progresscdata(:,markers(ii)+[-1,0],:) = highlight;
    end
    
    % Set the image into the checkbox
    entry.BarCData = progresscdata;
    set( entry.Progress, 'cdata', progresscdata );
    updated = true;
    
elseif filled > lastfilled
    % Just need to update the existing data
    progresscdata = entry.BarCData;
    startIdx = max(1,lastfilled-1);
    % Repmat is the obvious way to fill the bar, but BSXFUN is often
    % faster. Indexing is obscure but faster still.
    progresscdata(:,startIdx:filled,:) = iMakeBarImage(entry.CData, startIdx, filled);
    
    % Add light/shadow around the markers
    markers = round( (0.1:0.1:val)*psize(1) );
    markers(markers<startIdx | markers>(filled-2)) = [];
    highlight = [marker_weight*entry.CData, 255 - marker_weight*(255-entry.CData)];
    for ii=1:numel( markers )
        progresscdata(:,markers(ii)+[-1,0],:) = highlight;
    end
    
    entry.BarCData = progresscdata;
    set( entry.Progress, 'CData', progresscdata );
    updated = true;
end

% As an optimization, don't update any text if the bar didn't move
if ~updated
    return
end

% Now work out the remaining time
minTime = 3; % secs
if val <= 0
    % Zero value, so clear the eta
    entry.Created = tic();
    elapsedtime = 0;
    etaString = '';
else
    elapsedtime = round(toc( entry.Created )); % in seconds
    
    % Only show the remaining time if we've had time to estimate
    if elapsedtime < minTime
        % Not enough time has passed since starting, so leave blank
        etaString = '';
    else
        % Calculate a rough ETA
        eta = elapsedtime * (1-val) / val;
        etaString = iGetTimeString( eta );
    end
end

if ~isequal( etaString, entry.ETAString )
    set( entry.ETAText, 'String', etaString );
    entry.ETAString = etaString;
    updated = true;
end

% Update the label too
if elapsedtime > minTime
    decval = round( val*100 );
    if force || (decval ~= round( lastval*100 ))
        labelstr = [entry.Label, sprintf( ' (%d%%)', decval )];
        set( entry.LabelText, 'String', labelstr );
        updated = true;
    end
end

end

function eta = iGetTimeString( remainingtime )
if remainingtime > 172800 % 2 days
    eta = sprintf( '%d days', round(remainingtime/86400) );
else
    if remainingtime > 7200 % 2 hours
        eta = sprintf( '%d hours', round(remainingtime/3600) );
    else
        if remainingtime > 120 % 2 mins
            eta = sprintf( '%d mins', round(remainingtime/60) );
        else
            % Seconds
            remainingtime = round( remainingtime );
            if remainingtime > 1
                eta = sprintf( '%d secs', remainingtime );
            elseif remainingtime == 1
                eta = '1 sec';
            else
                eta = ''; % Nearly done (<1sec)
            end
        end
    end
end
end

function entry = iUpdateBusyEntry( entry )
% Update a "busy" progress bar
% Make sure the widget is still OK
if ~ishandle(entry.Progress)
    return
end
% Work out the new position. Since the bar is 0.1 long and needs to bounce,
% the position varies from 0 up to 0.9 then back down again. We achieve
% this with judicious use of "mod" with 1.8.
entry.Value = mod(entry.Value+0.01,1.8);
val = entry.Value;
if val > 0.9
    % Moving backwards
    val = 1.8 - val;
end
psize = entry.ProgressSize;
startIdx = max( 1, round( val*psize(1) ) );
endIdx = max( 1, round( (val+0.1)*psize(1) ) );
barLength = endIdx - startIdx + 1;

% Create the image
bgim = entry.BackgroundCData(:,ones( 1, psize(1) ),:);
barim = iMakeBarImage(entry.CData, 1, barLength);
bgim(:,startIdx:endIdx,:) = barim;

% Put it into the widget
entry.BarCData = bgim;
set( entry.Progress, 'CData', bgim );
end

function barim = iMakeBarImage(strip, startIdx, endIdx)
shadow1_weight = 0.4;
shadow2_weight = 0.7;
barLength = endIdx - startIdx + 1;
% Repmat is the obvious way to fill the bar, but BSXFUN is often
% faster. Indexing is obscure but faster still.
barim = strip(:,ones(1, barLength),:);
% Add highlight to the start of the bar
if startIdx <= 2 && barLength>=2
    barim(:,1,:) = 255 - shadow1_weight*(255-strip);
    barim(:,2,:) = 255 - shadow2_weight*(255-strip);
end
% Add shadow to the end of the bar
if endIdx>=4 && barLength>=2
    barim(:,end,:) = shadow1_weight*strip;
    barim(:,end-1,:) = shadow2_weight*strip;
end
end

function iCloseFigure( fig, evt )
% Closing the figure just makes it invisible
Workbar closeall
end

function iDeleteFigure( fig )
% Actually destroy the figure
busytimer = getappdata( fig, 'BusyTimer' );
if ~isempty(busytimer)
    stop( busytimer );
    delete( busytimer );
end
delete( fig );
end

function iRedraw( fig, evt )
entries = getappdata( fig, 'ProgressEntries' );
fobj = handle( fig );
p = fobj.Position;
% p = get( fig, 'Position' );
border = 5;
textheight = 16;
barheight = 16;
panelheight = 10;
N = max( 1, numel( entries ) );

% Check the height is correct
heightperentry = textheight+barheight+panelheight;
requiredheight = 2*border + N*heightperentry - panelheight;
if ~isequal( p(4), requiredheight )
    p(2) = p(2) + p(4) - requiredheight;
    p(4) = requiredheight;
    % In theory setting the position should re-trigger this callback, but
    % in practice it doesn't, probably because we aren't calling "drawnow".
    set( fig, 'Position', p )
end
ypos  = p(4) - border;
width = p(3) - 2*border;
setappdata( fig, 'DefaultProgressBarSize', [width barheight] );

for ii = 1:numel( entries )
    set( entries(ii).LabelText, 'Position', [border ypos-textheight width*0.75 textheight] );
    set( entries(ii).ETAText, 'Position', [border+width*0.75 ypos-textheight width*0.25 textheight] );
    ypos = ypos - textheight;
    if entries(ii).CanCancel
        set( entries(ii).Progress, 'Position', [border ypos-barheight width-barheight+1 barheight] );
        entries(ii).ProgressSize = [width-barheight barheight];
        set( entries(ii).CancelButton, 'Visible', 'on', 'Position', [p(3)-border-barheight ypos-barheight barheight barheight] );
    else
        set( entries(ii).Progress, 'Position', [border+16 ypos-barheight width+1-16 barheight] );
        entries(ii).ProgressSize = [width barheight];
        set( entries(ii).CancelButton, 'Visible', 'off' );
    end
    ypos = ypos - barheight;
    set( entries(ii).Panel, 'Position', [-500 ypos-500-panelheight/2 p(3)+1000 500] );
    ypos = ypos - panelheight;
    entries(ii) = iUpdateEntry( entries(ii), true );
end
setappdata( fig, 'ProgressEntries', entries );
end

function cdata = iMakeCross( sz )
% Create a cross-shape image

cdata = nan( sz, sz );
for ii=1:sz
    cdata(ii,ii) = 0;
    cdata(sz-ii+1,ii) = 0;
end
for ii=2:sz
    cdata(ii,ii-1) = 0;
    cdata(ii-1,ii) = 0;
    cdata(sz-ii+1,ii-1) = 0;
    cdata(ii,sz-ii+2) = 0;
end
cdata = cat( 3, cdata, cdata, cdata );

end

function cdata = iMakeStop( sz )
% Create a cross-shape image

cdata = true(sz);
cdata(2:end-1,2:end-1) = false;
cdata = cat( 3, cdata, cdata, cdata );

end

function cdata = iMakePause( sz )

cdata = nan( sz, sz );
cdata(2:end-1,[2 3 6 7]) = 0;
cdata = cat( 3, cdata, cdata, cdata );

end

function cdata = iMakePlay( sz )

cdata = [
    NaN  NaN  0    NaN  NaN  NaN  NaN  NaN
    NaN  NaN  0    0    NaN  NaN  NaN  NaN
    NaN  NaN  0    0    0    NaN  NaN  NaN
    NaN  NaN  0    0    0    0    NaN  NaN
    NaN  NaN  0    0    0    0    0    NaN
    NaN  NaN  0    0    0    NaN  NaN  NaN
    NaN  NaN  0    0    NaN  NaN  NaN  NaN
    NaN  NaN  0    NaN  NaN  NaN  NaN  NaN];
cdata = cat( 3, cdata, cdata, cdata );

end

function iTimerFcn(fig)
% Timer callback for updating stuff every so often
entries = getappdata( fig, 'ProgressEntries' );
for ii = 1:numel(entries)
    if entries(ii).Busy
        entries(ii) = iUpdateBusyEntry(entries(ii));
    end
end
setappdata( fig, 'ProgressEntries', entries );
end

% Copyright (c) 2010, The MathWorks, Inc. BSD 3-clause, full text in LICENSE.md.
