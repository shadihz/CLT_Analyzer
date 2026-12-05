function guiStudies(fig,parent)
% GUISTUDIES  Analysis > Studies (plan W2b S5): a question first, then its method (the old GUI's study kinds) and only the inputs that
% question needs (blocks shown by studyView): sweep, result and step, random inputs / design factors, test data; Run study.
% Module: gui (private)  |  used by: guiStepAnalysis
L = studyLists(); g = uigridlayout(parent,[9 1]); g.RowHeight = {'fit','fit','fit','fit','fit',150,'fit',130,'fit'}; g.Scrollable = 'on';
uilabel(g,'Text','Studies','FontSize',18,'FontWeight','bold');
q = uigridlayout(g,[2 2]); q.ColumnWidth = {'fit','1x'}; q.Padding = [0 0 0 0];
uilabel(q,'Text','Question:'); uidropdown(q,'Tag','v3SdQ','Items',L.questions,'ItemsData',1:4,'ValueChangedFcn',guarded(fig,@() studyEdit(fig,'v3SdQ')));
uilabel(q,'Text','Method:'); uidropdown(q,'Tag','v3SdKind','Items',L.kinds{1},'ValueChangedFcn',guarded(fig,@() studyEdit(fig,'v3SdKind')));
b = studyBlock(g,'v3SdBlkSweep',3);
plCtl(fig,b,'parameter','v3SdPar','drop',{L.pars,L.pars}); plCtl(fig,b,'plies / material and property / component','v3SdTarget','text');
plCtl(fig,b,'from','v3SdFrom','num',[-Inf Inf]); plCtl(fig,b,'to','v3SdTo','num',[-Inf Inf]); plCtl(fig,b,'points','v3SdN','num',[2 200]);
b = studyBlock(g,'v3SdBlkOut',2);
plCtl(fig,b,'result','v3SdOut','drop',L.outs); plCtl(fig,b,'sensitivity step [%]','v3SdDelta','num',[0.1 50]);
b = studyBlock(g,'v3SdBlkRv',1); b.RowHeight = {'1x','fit'};
t = plTable(fig,b,'v3SdRv',{'random input / factor','target','distribution','CoV [%]'}, ...
    {{'Material property','Load component','Ply thickness','Ply angle'},'char',{'normal','lognormal','weibull'},'numeric'},{150,'auto',100,70});
t.CellEditCallback = guarded(fig,@() studyEdit(fig,'v3SdRv'));
t.Tooltip = 'Mean = the current value. Target as for the sweep: material row and property (1 Xt), load component (1 = Nx), ply numbers. Design of experiments: low / high = value -/+ CoV.';
c = uigridlayout(b,[1 2]); c.Padding = [0 0 0 0];
uibutton(c,'Text','Add random input','Tag','v3SdAddRv','ButtonPushedFcn',guarded(fig,@() studyEdit(fig,'add')));
uibutton(c,'Text','Delete random input','Tag','v3SdDelRv','ButtonPushedFcn',guarded(fig,@() studyEdit(fig,'del')));
b = studyBlock(g,'v3SdBlkMc',4);
plCtl(fig,b,'samples','v3SdMcN','num',[10 1e6]); plCtl(fig,b,'seed','v3SdSeed','num',[0 2^31]);
set([findall(b,'Tag','v3SdMcN') findall(b,'Tag','v3SdSeed')],'RoundFractionalValues','on');
plCtl(fig,b,'ultimate too (slower)','v3SdUlt','box'); h = plCtl(fig,b,'correlations','v3SdCorr','text');
h.Tooltip = 'Correlated random inputs: triples ''row row rho'' of the table above, separated by ; (Gaussian copula: rho is the correlation of the normal scores).';
uibutton(b,'Text','Random inputs from material SD','Tag','v3SdFromSD','Tooltip','One random input per imported property with an SD (strengths Weibull, others normal), CoV = SD / mean.', ...
    'ButtonPushedFcn',guarded(fig,@() studyEdit(fig,'sd')));
b = studyBlock(g,'v3SdBlkData',1); b.RowHeight = {'fit','1x','fit'};
uilabel(b,'Text','Test data (one sample: values; batches and environments: one line per specimen "environment batch value"):');
uitextarea(b,'Tag','v3SdData','ValueChangedFcn',guarded(fig,@() modelEdit(fig,'v3SdData')));
plCtl(fig,b,'also modified CV (CMH-17 8.4.4)','v3SdModCV','box');
uibutton(g,'Text','Run study','Tag','v3SdRun','FontWeight','bold','ButtonPushedFcn',guarded(fig,@() studyRun(fig)));
studyView(fig);
end
