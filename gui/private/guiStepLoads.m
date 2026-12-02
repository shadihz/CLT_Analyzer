function guiStepLoads(fig,parent)
% GUISTEPLOADS  step 2 Loads & environment: laminate loads N, M; environment (on/off, service T, cure T, moisture) with a folded
% Advanced block (gradient, moisture through the thickness, humidity, exposure, wet faces, degradation) and an info line.
% Per-material k3, D3, Mm are fields of the material form (plan W2b S2).
% Module: gui (private)  |  used by: guiShell
g = uigridlayout(parent,[4 2]); g.RowHeight = {'fit','fit','fit','1x'}; g.Padding = [0 0 0 0];
t = uilabel(g,'Text','2 Loads & environment','FontSize',18,'FontWeight','bold'); t.Layout.Column = [1 2];
t = uilabel(g,'Text','Section forces and moments on the laminate, and the service environment. The analysis updates as you type.', ...
    'FontColor',[0.35 0.38 0.44]); t.Layout.Column = [1 2];
pL = uipanel(g,'Title','Laminate loads','FontWeight','bold'); pL.Layout.Row = 3; pL.Layout.Column = 1;
gL = uigridlayout(pL,[4 3]); gL.RowHeight = {'fit','fit','fit','fit'};
nm = {'Nx [N/mm]','Ny [N/mm]','Nxy [N/mm]','Mx [N.mm/mm]','My [N.mm/mm]','Mxy [N.mm/mm]'};
for k = 1:6
    lb = uilabel(gL,'Text',nm{k}); lb.Layout.Row = 2*ceil(k/3) - 1; lb.Layout.Column = mod(k-1,3) + 1;
    ed = uieditfield(gL,'numeric','Tag',sprintf('v3Load%d',k),'ValueChangedFcn',guarded(fig,@() modelEdit(fig,sprintf('v3Load%d',k))));
    ed.Layout.Row = 2*ceil(k/3); ed.Layout.Column = mod(k-1,3) + 1;
end
pE = uipanel(g,'Title','Environment','FontWeight','bold'); pE.Layout.Row = 3; pE.Layout.Column = 2;
gE = uigridlayout(pE,[5 1]); gE.RowHeight = {'fit','fit','fit',0,'fit'};
envBox(fig,gE,'Include temperature and moisture (residual stresses, warpage)','v3EnvOn');
envRow(fig,uigridlayout(gE,[2 3]),{'Service T [C]','v3EnvT',[-Inf Inf];'Cure (stress-free) T [C]','v3EnvTsf',[-Inf Inf];'Moisture [% mass]','v3EnvM',[0 10]});
uibutton(gE,'Text',[char(9656) ' Advanced: gradient, moisture uptake, property degradation'],'Tag','v3EnvAdvanced','HorizontalAlignment','left', ...
    'FontWeight','bold','FontColor',[0.12 0.37 0.75],'BackgroundColor',[1 1 1],'ButtonPushedFcn',guarded(fig,@() foldBlock(fig,'v3EnvAdvBlock','v3EnvAdvanced')));
envAdvancedBlock(fig,gE);
uilabel(gE,'Text','','Tag','v3EnvInfo','WordWrap','on','FontAngle','italic');
n = uilabel(g,'Text',['Per-material data of the environment (conductivity k3, diffusivity D3, saturation moisture Mm) are in the material ' ...
    'form (Materials..., tab Thermal & moisture).'],'WordWrap','on','FontColor',[0.35 0.38 0.44],'VerticalAlignment','top');
n.Layout.Row = 4; n.Layout.Column = [1 2];
end
