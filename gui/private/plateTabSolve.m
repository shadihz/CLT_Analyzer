function plateTabSolve(fig,tab)
% PLATETABSOLVE  tab Solve: static, natural frequencies and buckling (modes), convergence study, transient response with its five
% inputs in one visible row (fixes the W2a layout bug), and a folded Advanced block (shear rule, theory, stabilisation, large
% deflection, finite strain, notched strength).
% Module: gui (private)  |  used by: guiPlate
g = uigridlayout(tab,[8 1]); g.RowHeight = {'fit','fit','fit','fit','fit','fit','fit',0}; g.Scrollable = 'on';
b = @(p,t,tag,k) uibutton(p,'Text',t,'Tag',tag,'FontWeight','bold','ButtonPushedFcn',guarded(fig,@() plateSolveCb(fig,k)));
b(g,'Solve static: pressure and loads, with failure check','v3PlSolve','static');
e = uigridlayout(g,[1 4]); e.ColumnWidth = {'fit',60,'1x','1x'}; e.Padding = [0 0 0 0];
plCtl(fig,e,'modes','v3PlNmodes','num',[1 20]); b(e,'Natural frequencies','v3PlModal','modal'); b(e,'Buckling load factor','v3PlBuckle','buckle');
b(g,'Convergence study: current mesh x1, x2, x4 (Richardson)','v3PlConv','convergence');
uilabel(g,'Text','Transient response (time history, linear; Newmark average acceleration)','FontWeight','bold');
t = uigridlayout(g,[2 5]); t.RowHeight = {'fit','fit'}; t.Padding = [0 0 0 0];
lb = {'load history','duration / period [s]','end time [s] (0 = auto)','time step [s] (0 = T1/40)','damping ratio [%]'};
for k = 1:5, l = uilabel(t,'Text',lb{k},'WordWrap','on'); l.Layout.Row = 1; l.Layout.Column = k; end
h = uidropdown(t,'Tag','v3PlTrHist','Items',{'step','rectangular pulse','ramp','half-sine pulse','sine','triangular pulse'}, ...
    'ItemsData',{'step','pulse','ramp','halfsine','sine','triangle'},'ValueChangedFcn',guarded(fig,@() modelEdit(fig,'v3PlTrHist'))); h.Layout.Row = 2; h.Layout.Column = 1;
tags = {'v3PlTrTd','v3PlTrT','v3PlTrDt','v3PlTrZeta'}; lim = {[0 Inf],[0 Inf],[0 Inf],[0 50]};
for k = 1:4, h = uieditfield(t,'numeric','Tag',tags{k},'Limits',lim{k},'ValueChangedFcn',guarded(fig,@() modelEdit(fig,tags{k}))); h.Layout.Row = 2; h.Layout.Column = k + 1; end
b(g,'Transient response','v3PlTransient','transient');
uibutton(g,'Text',[char(9656) ' Advanced: transverse shear, plate theory, large deflection, notched strength'],'Tag','v3PlAdvanced','HorizontalAlignment','left', ...
    'FontWeight','bold','FontColor',[0.12 0.37 0.75],'BackgroundColor',[1 1 1],'ButtonPushedFcn',guarded(fig,@() foldBlock(fig,'v3PlAdvBlock','v3PlAdvanced')));
plateAdvBlock(fig,g);
end
