function o = ptQuadHeader(c,Res,Rec)
% PTQUADHEADER  model line of a general-mesh result, the largest tangential resultant at the hole / notch edge, the mesh advisor or
% refinement lines (old GUI ptQuadHeader).
% Module: gui (private)  |  used by: modelPlateText
o = {ptQuadModel(Res)};
if isfield(Res.mesh,'nr') && all(isfinite(Rec.Nx))
    [Nt,xr,yr] = plateRimStress(Res,Rec); [Ntm,ir] = max(abs(Nt));
    if Ntm > 1e-9, o{end+1} = sprintf('Edge of the hole / notch: largest tangential membrane resultant |N_t| = %.4g N/mm (mean stress %.4g MPa) at (%.2f, %.2f), extrapolated to the edge. Divide by your nominal resultant for Kt.',Ntm,Ntm/c.R.h,xr(ir),yr(ir)); end   % zero in pure bending
end
if ~isempty(c.mi.adapt), o = [o c.mi.adapt.lines];
elseif strcmp(c.p.mesh,'scenario') && ~isempty(c.mi.why), o{end+1} = ['Mesh advisor (scenario rules) on the general mesh, graded toward: ' strjoin(c.mi.why,'; ')];
elseif strcmp(c.p.mesh,'scenario'), o{end+1} = 'Mesh advisor (scenario rules) works on the rectangular grid only: the mesh as set is used (choose auto: error target).';
end
end
