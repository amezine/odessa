function obj = set(obj, varargin)

if nargout
   obj = obj.copy;
end
    
    set_(obj,varargin{:});
    
    if nargout ; return ; end
    
    evts = events(obj);
    %notification(obj,strcat(varargin(1:2:end),'Set'));
     
end
