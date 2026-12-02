function plvQuery(fig)
% PLVQUERY  node and element at the query point: displacements, resultants, failure and the ply stresses, on top of the plate report
% until the model changes (appdata plQuery; old GUI queryAt).
% Module: gui (private)  |  used by: plvTools
m = getappdata(fig,'model'); pr = m.res.plate; s = plvState(fig); x = s.q(1); y = s.q(2);
if isempty(pr) || isempty(pr.Res) || isempty(pr.Rec), error('Query: solve the plate first.'); end
q = plateQuery(pr.Res,pr.Rec,x,y); L = m.res.L; isCore = m.res.R.Me.Ez(L.mat(:)) > 0;
o = {sprintf('QUERY at (%.4g, %.4g):',x,y)};
if q.node > 0, o{end+1} = sprintf('  node %d at (%.4g, %.4g): u = %.4g, v = %.4g, w = %.5g mm, beta_x = %.4g, beta_y = %.4g rad',q.node,q.xn,q.yn,q.u,q.v,q.w,q.bx,q.by); end
if q.elem == 0
    o{end+1} = '  no element here (hole, cutout or outside the plate)';
else
    o{end+1} = sprintf('  element %d, centre (%.4g, %.4g): Nx, Ny, Nxy = %.4g, %.4g, %.4g N/mm; Mx, My, Mxy = %.4g, %.4g, %.4g N.mm/mm',q.elem,q.xc,q.yc,q.Nx,q.Ny,q.Nxy,q.Mx,q.My,q.Mxy);
    o{end+1} = sprintf('  max failure index %.3f (critical ply %d), min strength ratio %.3f, delamination index %.3f',q.FImax,q.crit,q.SRmin,q.delMax);
    for k = 1:numel(L.t)
        nm = ternary(isCore(k),'core',sprintf('%g%s',L.th(k),char(176)));
        o{end+1} = sprintf('    ply %d (%s): sigma_1 %.4g / %.4g, sigma_2 %.4g / %.4g, tau_12 %.4g / %.4g MPa (bottom / top), FI %.3f', ...
            k,nm,q.sg1(2*k-1),q.sg1(2*k),q.sg2(2*k-1),q.sg2(2*k),q.st12(2*k-1),q.st12(2*k),q.FIply(k)); %#ok<AGROW>
    end
end
setappdata(fig,'plQuery',[o {''}]); plateResultsView(fig);
setStatus(fig,sprintf('Query at (%.4g, %.4g): node %d, element %d: see the top of the plate report.',x,y,q.node,q.elem),'info');
end
