function anaLaminate(fig,parent)
% ANALAMINATE  Analysis > Laminate options (plan W2b S3): failure criterion, Tsai-Wu F12*, in-situ strengths, nonlinear in-plane
% shear, free-edge strip width, and a folded block with the failure mechanisms of the criterion "Mechanism-based".
% Module: gui (private)  |  used by: guiStepAnalysis
g = uigridlayout(parent,[2 1]); g.RowHeight = {'fit','1x'}; g.Padding = [0 0 0 0];
p = uipanel(g,'Title','Laminate options','FontWeight','bold');
o = uigridlayout(p,[5 1]); o.RowHeight = {'fit','fit','fit','fit',0};
c = uigridlayout(o,[2 3]); c.RowHeight = {'fit','fit'}; c.ColumnWidth = {'1x',110,'1x'}; c.Padding = [0 0 0 0];
uilabel(c,'Text','Failure criterion (failure indices, envelopes, plate maps)'); uilabel(c,'Text','Tsai-Wu F12*'); uilabel(c,'Text','');
uidropdown(c,'Tag','v3Crit','Items',critNames(),'ItemsData',1:7,'ValueChangedFcn',guarded(fig,@() modelEdit(fig,'v3Crit')));
uieditfield(c,'numeric','Tag','v3F12','ValueChangedFcn',guarded(fig,@() modelEdit(fig,'v3F12')));
uicheckbox(c,'Text','In-situ strengths','Tag','v3InSitu','ValueChangedFcn',guarded(fig,@() modelEdit(fig,'v3InSitu')), ...
    'Tooltip','Transverse tensile and shear strengths of each ply as it sits in the laminate (Camanho et al. 2006): unidirectional plies with measured GIc / GIIc (library column in-situ = 1); the report lists the values.');
uicheckbox(o,'Text',['Nonlinear in-plane shear (Ramberg-Osgood K, n of each material in the material form, 0 = linear): progressive ' ...
    'damage and +-45 test in the report'],'Tag','v3NlShear','WordWrap','on','ValueChangedFcn',guarded(fig,@() modelEdit(fig,'v3NlShear')));
envRow(fig,uigridlayout(o,[2 3]),{'Free edge: strip half width / laminate thickness (Results > Laminate > Free edge)','v3FeB',[2 100]});
uibutton(o,'Text',[char(9656) ' Advanced: failure mechanisms (criterion "Mechanism-based")'],'Tag','v3MechAdvanced','HorizontalAlignment','left', ...
    'FontWeight','bold','FontColor',[0.12 0.37 0.75],'BackgroundColor',[1 1 1],'ButtonPushedFcn',guarded(fig,@() foldBlock(fig,'v3MechAdvBlock','v3MechAdvanced')));
mechAdvancedBlock(fig,o);
end
