function shellNote(parent,title,text)
% SHELLNOTE  a step page that holds only a heading and one explaining paragraph (steps not yet rebuilt).
% Module: gui (private)  |  used by: guiShell
g = uigridlayout(parent,[3 1]); g.RowHeight = {'fit','fit','1x'};
uilabel(g,'Text',title,'FontSize',18,'FontWeight','bold');
uilabel(g,'Text',text,'WordWrap','on');
end
