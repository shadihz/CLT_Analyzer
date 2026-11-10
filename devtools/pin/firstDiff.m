function s = firstDiff(a,b,p)
s = '';
if ~strcmp(class(a),class(b)), s = [p ' class']; return; end
if isstruct(a)
    if ~isequal(size(a),size(b)) || ~isequal(sort(fieldnames(a)),sort(fieldnames(b))), s = [p ' fields/size']; return; end
    for i = 1:numel(a), for f = fieldnames(a)', s = firstDiff(a(i).(f{1}),b(i).(f{1}),sprintf('%s(%d).%s',p,i,f{1})); if ~isempty(s), return; end, end, end
elseif iscell(a)
    if ~isequal(size(a),size(b)), s = [p ' size']; return; end
    for i = 1:numel(a), s = firstDiff(a{i},b{i},sprintf('%s{%d}',p,i)); if ~isempty(s), return; end, end
elseif isa(a,'function_handle')
    if ~strcmp(func2str(a),func2str(b)), s = [p ' handle']; end
elseif ~isequaln(a,b)
    if isnumeric(a) && isequal(size(a),size(b)), s = sprintf('%s max diff %.3g',p,max(abs(double(a(:))-double(b(:))))); else, s = [p ' value']; end
end
end
