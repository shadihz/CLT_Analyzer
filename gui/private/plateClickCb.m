function plateClickCb(fig,act,evt)
% PLATECLICKCB  clicks on the Analysis > Plate preview: act 'press' (a click; in mode 'move' it only picks the vertex and waits for
% the release), 'release' (end of a move), 'new' (button New outline). The rules are plateClick's; a changed plate goes through
% plateChanged as every other plate edit.
% Module: gui (private)  |  used by: guiPlate
m = getappdata(fig,'model'); tg = @(t) findall(fig,'Tag',t); ax = tg('v3PlPreview'); mode = tg('v3PlClick').Value;
o = struct('type',tg('v3PlPlace').Value,'snap',tg('v3PlSnap').Value,'from',[]); xy = [0 0];
if ~strcmp(act,'new'), xy = clickPoint(ax,evt); end
if strcmp(act,'new'), mode = 'new'; set(tg('v3PlClick'),'Value','vertex');
elseif strcmp(act,'release'), fig.WindowButtonUpFcn = ''; mode = 'move'; o.from = getappdata(fig,'plDragFrom');
elseif strcmp(mode,'move'), setappdata(fig,'plDragFrom',xy); fig.WindowButtonUpFcn = @(~,e) guardRun(fig,@plateClickCb,{fig,'release',e}); return
end
p = plateClick(m.plate,mode,xy(1),xy(2),o);
if isequal(p,m.plate), return; end
m.plate = p; plateChanged(fig,m,ternary(strcmp(mode,'new'),'v3PlTri','v3PlPreview'));
if strcmp(mode,'new'), setStatus(fig,'New outline: click the vertices on the plate view in order (at least three; the outline closes by itself).','info'); end
end
