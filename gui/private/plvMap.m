function plvMap(fig)
% PLVMAP  2-D map of the shown field (plvMapField), a mode shape, or the model alone before a solve; outline, cutouts, loads and
% supports on top (old GUI refreshPlatePlots).
% Module: gui (private)  |  used by: plvDraw
ax = findall(fig,'Tag','v3PlFieldMap'); m = getappdata(fig,'model'); pr = m.res.plate; s = plvState(fig);
cla(ax); colorbar(ax,'off'); hold(ax,'on');
if s.field == 22 && ~isempty(pr) && ~isempty(pr.eig)
    plvEigDraw(ax,pr.eig,s.eig,1,true); colormap(ax,jet(256)); colorbar(ax); title(ax,pr.eig.titles{s.eig},'Interpreter','none');
elseif isempty(pr) || isempty(pr.Res) || isempty(pr.Rec)
    title(ax,ternary(~isempty(pr) && isfield(pr,'zone') && ~isempty(pr.zone),'No ply field maps with laminate zones (X33): see the report','Solve the plate (Analysis > Plate) to see the field map'));
else
    plvMapField(ax,m,pr,s);
end
plPrevOverlay(ax,m.plate,[]);
end
