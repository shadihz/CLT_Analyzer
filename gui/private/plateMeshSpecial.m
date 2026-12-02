function t = plateMeshSpecial(p)
% PLATEMESHSPECIAL  mesh summary of the auto modes, then of the free outline, the four-sided plate and the mapped hole / notch
% mesh (plateMeshOutline); '' for the manual grid (old GUI specialMeshText).
% Module: gui (private)  |  used by: plateMeshText
grid = ~p.quad(1) && ~p.map(1) && ~p.tri(1); t = '';
if ~strcmp(p.mesh,'manual') && grid
    t = sprintf('Auto mesh (%s): the node lines are placed at SOLVE PLATE, starting from %d x %d elements; the report lists them.',p.mesh,round(p.nx),round(p.ny));
elseif ~grid && strcmp(p.mesh,'error')
    t = sprintf('Auto mesh (error target %g %%): the mesh set below is the start mesh; SOLVE PLATE adapts it (the report lists the rounds).',p.target);
elseif ~grid
    t = plateMeshOutline(p);
end
end
