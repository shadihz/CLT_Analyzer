function mechAdvancedBlock(fig,o)
% MECHADVANCEDBLOCK  the folded block of Analysis > Laminate options (row 5 of o, height 0 until unfolded): the seven failure
% mechanisms (switch, name, criterion) and the scenario parameters (the old GUI's Failure settings, items 6).
% Module: gui (private)  |  used by: guiStepAnalysis
b = uigridlayout(o,[3 1],'Tag','v3MechAdvBlock'); b.Layout.Row = 5; b.RowHeight = {'fit','fit','fit'}; b.BackgroundColor = [0.97 0.98 0.99];
gM = uigridlayout(b,[7 3]); gM.ColumnWidth = {26,'1x','1.3x'}; gM.RowHeight = repmat({'fit'},1,7); gM.RowSpacing = 2; gM.Padding = [0 0 0 0];
nm = mechNames(); op = mechOptions();
for k = 1:7
    t = sprintf('v3MechOn%d',k); uicheckbox(gM,'Text','','Tag',t,'ValueChangedFcn',guarded(fig,@() modelEdit(fig,t)));
    uilabel(gM,'Text',nm{k},'WordWrap','on');
    t = sprintf('v3MechCrit%d',k); uidropdown(gM,'Tag',t,'Items',op{k},'ItemsData',1:numel(op{k}),'ValueChangedFcn',guarded(fig,@() modelEdit(fig,t)));
end
L = [-Inf Inf];
envRow(fig,uigridlayout(b,[2 4]),{'kink phi0 [deg]','v3MechPhi0',L;'fibre d [um]','v3MechD',L;'IFSS [MPa]','v3MechIfss',L;'Vf [-]','v3MechVf',L});
envRow(fig,uigridlayout(b,[2 4]),{'l_e [mm]','v3MechLe',L;'process zone [mm]','v3MechZl',L;'BK exponent [-]','v3MechEta',L});
c = findall(b,'Tag','v3MechEta').Parent;
cb = uicheckbox(c,'Text','plate: geometric l_e','Tag','v3MechGeo','ValueChangedFcn',guarded(fig,@() modelEdit(fig,'v3MechGeo')));
cb.Layout.Row = 2; cb.Layout.Column = 4;
end
