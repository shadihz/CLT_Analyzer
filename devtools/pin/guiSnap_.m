function c = guiSnap_()
% digest of what the GUI window shows (refactor proof, X40): one sorted line per graphics object with its place (parent path), type,
% tag and visible content; numeric content as MD5, texts with solve times masked. Positions and sizes are left out (layout timing).
% shortcut: with two windows of this name (runGuiTest staleChecks) it takes the first findall returns, which can change between runs;
% compare such blocks against two reference runs (X40), or snapshot every window if it matters again.
fig = findall(0,'Type','figure','Name','Classical Laminate Theory - Laminate Analyzer v2');
if isempty(fig), c = {'no GUI window'}; return; end
P = {'XData','YData','ZData','CData','Vertices','Faces','FaceVertexCData','String','Text','Value','Data','Items','ItemsData', ...
     'CLim','Colormap','View','Limits','Ticks','TickLabels','Visible','Enable','Color','FaceColor','EdgeColor','FaceAlpha', ...
     'EdgeAlpha','LineStyle','LineWidth','Marker','DisplayName','ColumnName','RowName','Title','XLabel','YLabel','ZLabel','Label'};
h = findall(fig(1));
h = h(~arrayfun(@(x) strcmp(x.Type,'text') && isempty(x.String),h));   % empty texts show nothing; reading a label creates them
c = cell(numel(h),1);
for k = 1:numel(h)
    s = sprintf('%s | %s | %s',where(h(k)),h(k).Type,get(h(k),'Tag'));
    for p = P
        if ~isprop(h(k),p{1}), continue; end
        try, v = get(h(k),p{1}); catch, continue; end
        if isa(v,'matlab.graphics.Graphics') || isobject(v) && isprop(v,'String'), try, v = v.String; catch, continue; end; end
        s = sprintf('%s | %s=%s',s,p{1},enc(v));
    end
    c{k} = s;
end
c = sort(c);
end

function s = where(h)
% parent path: type and tag (and title of tabs / panels) up to the figure
s = '';
h = h.Parent;
while ~isempty(h) && ~isa(h,'matlab.ui.Root')
    t = ''; if isprop(h,'Title') && (ischar(h.Title) || isstring(h.Title)), t = char(h.Title); end
    s = sprintf('%s:%s:%s/%s',h.Type,get(h,'Tag'),t,s); h = h.Parent;
end
end

function s = enc(v)
if ischar(v) || isstring(v) || iscellstr(v)
    s = strjoin(cellstr(string(v)),char(10)); s = regexprep(s,'\d+(\.\d+)?\s*m?s\>','#t'); s = strrep(s,char(10),'\n');
    if numel(s) > 200, s = md5(s); end
elseif iscell(v)
    for k = 1:numel(v), if ischar(v{k}) || isstring(v{k}), v{k} = regexprep(char(v{k}),'\d+(\.\d+)?\s*m?s\>','#t'); end, end
    s = md5(v);
elseif isnumeric(v) || islogical(v)
    if numel(v) <= 4 && ismatrix(v), s = mat2str(v,17); else, s = md5(v); end
else
    s = md5(v);
end
end

function s = md5(v)
try, b = getByteStreamFromArray(v); catch, b = uint8(char(class(v))); end
d = java.security.MessageDigest.getInstance('MD5'); d.update(b); s = sprintf('%02x',typecast(d.digest(),'uint8'));
end
