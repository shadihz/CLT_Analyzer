function [o,id] = ptWorst(c,Res,Rec,ie)
% PTWORST  strain report, worst elements of the shown field, failed count, mechanism, delamination and energy release rate (old GUI
% ptWorst; the shown field is c.view).
% Module: gui (private)  |  used by: modelPlateText
o = plateStrainReport(Rec,c.R,c.L); id = [];
fW = c.view.field; if fW <= 5 || any(fW == [20 22 27]), fW = 19; end   % nodal, mode and count fields: list by failure index
kW = 'abs'; if any(fW == [18 19 23]), kW = 'max'; elseif any(fW == [21 30]), kW = 'min'; end   % 30: the most softened elements
[iW,vW] = plateWorst(plateElemField(Res,Rec,fW,c.view.ply,c.view.surf),kW,10); info = plateFieldInfo(fW);
o{end+1} = sprintf('  WORST ELEMENTS (%s [%s], shown field):',info.name,info.unit);
for q = 1:numel(iW), o{end+1} = sprintf('    element %d at (x=%.1f, y=%.1f): %.4g',iW(q),Rec.xc(iW(q)),Rec.yc(iW(q)),vW(q)); end %#ok<AGROW>
o{end+1} = sprintf('  failed elements: %d of %d',nnz(Rec.FImax >= 1),nnz(~isnan(Rec.FImax)));
if c.F.crit == 6 && Rec.mechGov(ie) > 0, mn = mechNames(); o{end+1} = sprintf('  governing mechanism at the worst element: %s',mn{Rec.mechGov(ie)}); end
if numel(c.L.t) > 1
    [dm,id] = max(Rec.delMax);
    o{end+1} = sprintf('  delamination index (interlaminar, indicative) max = %.3f at (x=%.1f, y=%.1f), interface between layers %d/%d',dm,Rec.xc(id),Rec.yc(id),Rec.delIf(id),Rec.delIf(id)+1);
    [gm,ig] = max(max(Rec.GI + Rec.GII,[],2));
    o{end+1} = sprintf('  max interface energy release rate G = %.2f J/m2 at (x=%.1f, y=%.1f)  (estimate; process zone = ply thickness unless set)',1e3*gm,Rec.xc(ig),Rec.yc(ig));
end
end
