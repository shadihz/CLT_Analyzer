function helpGuide()
% HELPGUIDE  Help > Plate guide: the plate and constraints guide (plateGuideText) in a window of its own (old GUI showGuide).
% Module: gui (private)  |  used by: shellMenus
g = uigridlayout(uifigure('Name','Plate & constraints - guide','Position',figPos(860,660)),[1 1]);
uitextarea(g,'Value',plateGuideText(),'Editable','off','FontName','Courier New','FontSize',12);
end
