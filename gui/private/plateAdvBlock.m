function plateAdvBlock(fig,g)
% PLATEADVBLOCK  the folded block of tab Solve (row 8 of g, height 0 until unfolded): transverse-shear rule, plate theory,
% stabilisation, large deflection (steps, imperfection, finite strain, arc-length path X91, bifurcations X102), notched strength (s0, d0, a0).
% Module: gui (private)  |  used by: plateTabSolve
b = uigridlayout(g,[8 4],'Tag','v3PlAdvBlock'); b.Layout.Row = 8; b.RowHeight = repmat({'fit'},1,8); b.ColumnWidth = {'fit','1x','fit','1x'};
b.BackgroundColor = [0.97 0.98 0.99];
h = plCtl(fig,b,'transverse shear','v3PlShear','drop',{{'5/6 (sandwich cores: equilibrium)','equilibrium (cylindrical bending)','ABAQUS rule (Theory Guide 3.6.8)','3-D matched (cylindrical bending)'},{'k','equilibrium','abaqus','3d'}});
h.Tooltip = ['Thick laminates (side / h below about 20; 3-D check, roadmap X89): ABAQUS rule for pure +-theta laminates, equilibrium ' ...
    'otherwise; 5/6 is too stiff (deflection up to 13 % low at side / h = 10). 3-D matched: exact in cylindrical bending at this ' ...
    'plate''s side / h, within 1.9 % of 3-D plates (Pagano, Savoia-Reddy; roadmap X92).'];
plCtl(fig,b,'plate theory','v3PlTheory','drop',{{'first-order shear (FSDT)','refined zigzag (RZT, thick sandwich and laminates)'},{'fsdt','rzt'}});
h = plCtl(fig,b,'stabilise in-plane','v3PlStab','box'); h.Layout.Column = [1 4];
h = plCtl(fig,b,'large deflection (geometric nonlinearity, von Karman)','v3PlNL','box'); h.Layout.Column = [1 4];
plCtl(fig,b,'load steps','v3PlNLsteps','num',[1 200]); plCtl(fig,b,'imperfection w0 [mm]','v3PlNLimp','num',[0 Inf]);
h = plCtl(fig,b,'finite membrane strain (Green-Lagrange; for membrane strains above about 2 %)','v3PlGreen','box'); h.Layout.Column = [1 4];
h.Tooltip = ['Validated before buckling (Hu 1995 Fig. 5 within 0.3 %); after buckling at large strain the curve may reach a load maximum: ' ...
    'switch on the arc-length path to pass it (roadmap X90, X91).'];
h = plCtl(fig,b,'arc-length path (passes load maxima and snap-through)','v3PlArc','box'); h.Layout.Column = [1 4];
h.Tooltip = ['Follows the equilibrium path past load maxima (Crisfield arc length, roadmap X91); load steps set the resolution and ' ...
    'the path stops after 10 x load steps. Not with a rigid edge (prescribed displacement) or the transient analysis.'];
h = plCtl(fig,b,'bifurcations','v3PlBranch','drop',{{'ignore','detect (report them)','switch branch (arc-length path)'},{'off','detect','switch'}});
h.Tooltip = ['Bifurcations (buckling of a perfect plate or arch, roadmap X102): detect reports the load factor of every limit point and ' ...
    'bifurcation; switch branch follows the buckled branch without an imperfection and needs the arc-length path.'];
plCtl(fig,b,'notched strength s0 [MPa] (0 = off)','v3PlNs0','num',[0 Inf]); plCtl(fig,b,'d0 [mm]','v3PlNd0','num',[1e-3 Inf]);
plCtl(fig,b,'a0 [mm]','v3PlNa0','num',[1e-3 Inf]);
end
