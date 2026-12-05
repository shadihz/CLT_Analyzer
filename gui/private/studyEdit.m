function studyEdit(fig,act)
% STUDYEDIT  the question list (the method becomes the question's first), the method list, the random-input table (cell edit, Add,
% Delete selected) into m.study (old GUI addRv, deleteRv); then studyView. The laminate is not re-analysed.
% Module: gui (private)  |  used by: guiStudies
m = getappdata(fig,'model'); L = studyLists(); v = @(t) get(findall(fig,'Tag',t),'Value');
switch act
    case 'v3SdQ',    m.study.kind = L.kinds{v('v3SdQ')}{1};
    case 'v3SdKind', m.study.kind = v('v3SdKind');
    case 'v3SdRv',   m.study.rv = get(findall(fig,'Tag','v3SdRv'),'Data');
    case 'add',      m.study.rv(end+1,:) = {'Material property','1 E1','normal',5};
    otherwise
        sel = plateSel(fig,'v3SdRv'); if isempty(sel), error('Select a random input (a cell of its row) first.'); end
        m.study.rv(sel,:) = []; setappdata(fig,'plSel_v3SdRv',[]);
end
setappdata(fig,'model',m); studyView(fig);
end
