function out = modelField(m,path,v)
% MODELFIELD  read (two arguments) or write (three: returns the model) a model field by a guiFields path: dotted names, '#k' =
% element k of a numeric vector.
% Module: gui (private)  |  used by: modelEdit, modelView
t = regexp(path,'^(.*?)(#(\d+))?$','tokens','once'); p = strsplit(t{1},'.'); k = str2double(t{2}(2:end));
if nargin < 3
    out = getfield(m,p{:}); if ~isnan(k), out = out(k); end
    return
end
if ~isnan(k), x = getfield(m,p{:}); x(k) = v; v = x; end
out = setfield(m,p{:},v);
end
