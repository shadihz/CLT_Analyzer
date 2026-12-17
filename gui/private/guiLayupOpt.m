function guiLayupOpt(fig,parent)
% GUILAYUPOPT  Analysis > Layup optimisation (plan W2b S6, old GUI Layup optimisation tab): objective, plies, material, ply t, safety
% factor; folded block "Design rules"; what the search uses; Run optimisation (results: Results > Layup optimisation).
% Module: gui (private)  |  used by: guiStepAnalysis
g = uigridlayout(parent,[6 1]); g.RowHeight = {'fit','fit','fit',0,'fit','fit'}; g.Scrollable = 'on'; m = getappdata(fig,'model');
uilabel(g,'Text','Layup optimisation','FontSize',18,'FontWeight','bold');
b = uigridlayout(g,[5 4]); b.ColumnWidth = {'fit','1x','fit','1x'}; b.Padding = [0 0 0 0];
plCtl(fig,b,'objective','v3OpObj','drop',{{'Maximum buckling load','Maximum first-ply failure load','Maximum of the smaller (buckling, failure)', ...
    'Fewest plies (both >= 1)','Stiffest (minimum strain energy, no failure, no buckling)', ...
    'Double-double: strongest [+-Phi/+-Psi]','Double-double: fewest plies (strength and buckling)'},{'buckling','failure','both','minplies','stiffness','ddStrength','ddPlies'}});
h = plCtl(fig,b,'plies (min max)','v3OpPlies','text'); h.Tooltip = 'Total plies, a multiple of 4; for the fewest plies: the range, e.g. 16 64.';
plCtl(fig,b,'material','v3OpMat','drop',{m.mats(:,1),1:size(m.mats,1)});
plCtl(fig,b,'ply t [mm]','v3OpT','num',[1e-3 10]); plCtl(fig,b,'safety factor','v3OpSF','num',[0.1 10]);
h = plCtl(fig,b,'re-rank on the plate model','v3OpFE','box'); h.Tooltip = 'The best K designs solved on the plate of Analysis > Plate (its supports, cutouts, zones, mesh) with the laminate loads as edge loads, then re-ranked (X32b).';
h = plCtl(fig,b,'designs re-ranked (K)','v3OpFEK','num',[1 200]); h.RoundFractionalValues = 'on';
h = plCtl(fig,b,'double-double: real stack','v3OpDDReal','box'); h.Tooltip = 'The [+-Phi/+-Psi]_nT stack itself (coupling B, moments) instead of the homogenized laminate (X34); n = plies / 4, or the fewest blocks for Fewest plies.';
uibutton(g,'Text',[char(9656) ' Design rules (allowed angles, contiguous plies, 10 % rule, ...)'],'Tag','v3OpRulesLink','HorizontalAlignment','left', ...
    'FontWeight','bold','FontColor',[0.12 0.37 0.75],'BackgroundColor',[1 1 1],'ButtonPushedFcn',guarded(fig,@() foldBlock(fig,'v3OpRules','v3OpRulesLink')));
b = uigridlayout(g,[5 4],'Tag','v3OpRules'); b.ColumnWidth = {'fit','1x','fit','1x'}; b.Padding = [0 0 0 0];
h = plCtl(fig,b,'allowed angles','v3OpAng','text'); h.Tooltip = 'Allowed angles: 0 and 90 as 2-ply stacks, any other theta as a +-theta pair (balanced).';
plCtl(fig,b,'max contiguous (0 = off)','v3OpContig','num',[0 100]); plCtl(fig,b,'max share [%] (0 = off)','v3OpShare','num',[0 100]);
plCtl(fig,b,'half-waves','v3OpMN','num',[1 30]);
h = plCtl(fig,b,'10 % rule','v3OpMin10','box'); h.Tooltip = 'At least 10 % of the plies in each of 0, +45, -45, 90 (CMH-17-3H B-5, NASA guideline 4).';
h = plCtl(fig,b,'+-45 outside','v3OpOuter','box'); h.Tooltip = 'A +-45 pair at each surface (CMH-17-3H B-12, NASA guideline 7).';
plCtl(fig,b,'no 0/90 contact','v3OpN090','box');
h = plCtl(fig,b,'single plies (unsymmetric)','v3OpSingle','box'); h.Tooltip = 'Any stack of single plies of the allowed angles (+-theta), B included; exact up to 100 000 designs, else a genetic algorithm (X34).';
h = plCtl(fig,b,'balanced','v3OpBal','box'); h.Tooltip = 'Single plies: as many -theta as +theta plies.';
set([findall(b,'Tag','v3OpContig') findall(b,'Tag','v3OpMN')],'RoundFractionalValues','on');
uilabel(g,'WordWrap','on','FontColor',[0.35 0.38 0.44],'Text',['Exact branch and bound over symmetric stacks of 0_2, +-theta, 90_2 for the plate a x b of ' ...
    'Analysis > Plate, the laminate loads, the environment and the failure settings (a mechanism criterion searches with Tsai-Wu). ' ...
    'Buckling: simply supported, closed form (with shear: Galerkin series), D16/D26 neglected. Double-double: every [+-Phi/+-Psi] on a grid, ' ...
    'homogenized (as LamSearch DD), plies in blocks of 4; material, ply t and safety factor apply, the design rules do not.']);
uibutton(g,'Text','Run optimisation','Tag','v3OpRun','FontWeight','bold','ButtonPushedFcn',guarded(fig,@() loRun(fig)));
end
