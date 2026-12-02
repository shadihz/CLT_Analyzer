function o = ptGridHeader(c,Res)
% PTGRIDHEADER  model line of a rectangular-grid result: mesh advisor and adaptive refinement (old GUI ptGridHeader).
% Module: gui (private)  |  used by: modelPlateText
o = {sprintf('Plate %g x %g mm, mesh %d x %d, %d DOF, %s/MITC4, solve %.2f s', ...
    Res.a,Res.b,Res.nx,Res.ny,Res.nd,ternary(isfield(Res,'psx'),'RZT (refined zigzag)','FSDT'),Res.tt)};
if ~isempty(c.mi.why)
    o{end+1} = sprintf('Mesh advisor: element size x %.3g..%.3g mm, y %.3g..%.3g mm; the%s mesh was graded toward: %s', ...
        min(Res.mesh.dxv),max(Res.mesh.dxv),min(Res.mesh.dyv),max(Res.mesh.dyv),ternary(isempty(c.mi.adapt),'',' start'),strjoin(c.mi.why,'; '));
elseif strcmp(c.p.mesh,'scenario'), o{end+1} = 'Mesh advisor (scenario rules): nothing to grade toward, uniform mesh.';
end
if ~isempty(c.mi.adapt), o = [o c.mi.adapt.lines]; end
end
