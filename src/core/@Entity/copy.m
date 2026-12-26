function [B, copyCode] = copy(A, Ob, copyCode)
% COPY Make a deep copy of an object.
%   The copyCode stuff is there to make sure circular references don't get
%   copied in infinite loops
%
% Syntax
%   B = copy(A)
%   B = copy(A,propertyName)
%
% Description
%   B = copy(A) make a deep copy of all properties of A in B. It is
%   different of a clone that will be obtained by command : B = A.
%
%   B = copy(A,propertyName) make a partial copy of A, copying only the
%   property asked, the rest is cloned
%
% Inspired by
%   Peter O'Connor

if nargin == 1 ; Ob = A ; end

if nargin == 2
    assert(any(strcmp(properties(A),Ob)),'%s is not a property of class %s',Ob,class(A));
    constructor = str2func(class(A));
    B = constructor();
    pause(0.001)
    if isa(A.(Ob),'Entity')
        B.(Ob) = A.(Ob).copy;
    else
        B.(Ob) = A.(Ob);
    end
    meta = metaclass(A);
    list = [meta.Properties{:}];
    pB = {list.Name};
    pB = pB(~strcmp(Ob,{list.Name}) & strcmp({list.SetAccess},'public') & strcmp({list.GetAccess},'public') & ~[list.Dependent] & ~[list.Transient]);
    pB = pB(end:-1:1);
    for i = 1:length(pB)
        B.(pB{i}) = A.(pB{i});
    end
    return
end


% Call Array/copy method for heterogeneous object
if isa(Ob,'Array') ; B = copy(Ob,A,copyCode) ; return ; end

% No need of deep copy
if isempty(Ob) || not(isa(Ob,'Entity') || isstruct(Ob)) ; B = Ob ; return; end

if isstruct(Ob)
    pB = fieldnames(Ob);
else
    meta = metaclass(Ob);
    list = [meta.Properties{:}];
    pB = {list.Name};
    pB = pB(strcmp({list.SetAccess},'public') & strcmp({list.GetAccess},'public') & ~[list.Dependent] & ~[list.Transient]);
    pB = pB(end:-1:1);
end

B(size(Ob,1),size(Ob,2)) = eval(class(Ob));

if nargin < 3 ; copyCode = ['c' num2str(typecast(now,'uint64'))]; end

for k = 1:numel(B)
    S = Ob(k);
    
    if  isa(S, 'Entity') && isfield(S.copies, copyCode)
        % If it's been copied already, return the copy
        B(k) = S.copies.(copyCode);
        continue
    end
    
    S.copies.(copyCode) = B(k);
    S.copyCode = copyCode;
    
    for i = 1:length(pB)
        B(k).(pB{i}) = A.copy(S.(pB{i}),copyCode);
    end
end

end
