function plvEdit(fig,tag)
% PLVEDIT  a control of the field-map page into the view state (guiFields view), then Results > Plate redrawn (the report's worst-element
% list follows the shown field). A cut that would keep nothing starts at the middle of the plate (V2); "keep mine" keeps the view
% on screen.
% Module: gui (private)  |  used by: plvCtl, plvNum
s = plvState(fig); F = guiFields('view'); v = get(findall(fig,'Tag',tag),'Value'); c0 = s.cut;
s = modelField(s,F{strcmp(F(:,1),tag),2},v);
if strcmp(tag,'v3PlCut') && s.cut > 1                  % a new direction, or a cut that would keep nothing, starts at the middle (V2)
    p = getappdata(fig,'model').plate; L = [p.a p.b]; L = L(s.cut - 1);
    if s.cut ~= c0 || ~(s.cutAt > 0 && s.cutAt < L), s.cutAt = L/2; end
end
if strcmp(tag,'v3PlView3p') && s.preset == 5, s.keep = get(findall(fig,'Tag','v3PlAx3'),'View'); end
setappdata(fig,'plView',s);
plateResultsView(fig);
end
