function studyView(fig)
% STUDYVIEW  the question and method lists from m.study.kind, only the input blocks of that question (the others folded to height
% 0), the random-input table from m.study.rv. The plain study controls are set by modelView (guiFields).
% Module: gui (private)  |  used by: guiStudies, studyEdit
s = getappdata(fig,'model').study; L = studyLists(); tg = @(t) findall(fig,'Tag',t);
if isempty(tg('v3SdQ')), return; end
q = find(cellfun(@(c) any(strcmp(c,s.kind)),L.kinds),1);
set(tg('v3SdQ'),'Value',q); set(tg('v3SdKind'),'Items',L.kinds{q},'Value',s.kind); set(tg('v3SdRv'),'Data',s.rv);
B = {'v3SdBlkSweep','v3SdBlkOut','v3SdBlkRv','v3SdBlkMc','v3SdBlkData'}; H = {'fit','fit',150,'fit',130};
for k = 1:5
    b = tg(B{k}); on = any(strcmp(L.blocks{q},B{k}));
    b.Visible = ternary(on,'on','off'); b.Parent.RowHeight{b.Layout.Row} = ternary(on,H{k},0);
end
end
