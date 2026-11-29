function materialCards(panel,m)
% MATERIALCARDS  one compact card per project material (name, E1 / E2 / G12); materials used by a layer in bold.
% Module: gui (private)  |  used by: layupView
delete(panel.Children);
n = size(m.mats,1); sch = materialSchema(); j = @(p) find(strcmp({sch.prop},p)) + 1;
g = uigridlayout(panel,[max(n,1) 1]); g.RowHeight = repmat({'fit'},1,max(n,1)); g.Padding = [0 0 0 0]; g.RowSpacing = 4;
used = ismember(m.mats(:,1),m.layers(:,1));
for k = 1:n
    c = uigridlayout(g,[2 1]); c.RowHeight = {'fit','fit'}; c.RowSpacing = 0; c.Padding = [8 4 8 4]; c.BackgroundColor = [0.97 0.98 0.99];
    uilabel(c,'Text',m.mats{k,1},'FontWeight',ternary(used(k),'bold','normal'),'WordWrap','on');
    uilabel(c,'Text',sprintf('E1 %g · E2 %g · G12 %g GPa',m.mats{k,j('E1')},m.mats{k,j('E2')},m.mats{k,j('G12')}),'FontColor',[0.35 0.38 0.44]);
end
end
