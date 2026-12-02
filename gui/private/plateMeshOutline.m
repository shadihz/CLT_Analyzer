function t = plateMeshOutline(p)
% PLATEMESHOUTLINE  mesh summary of the free outline (triangles from h), the four-sided plate or the mapped hole / notch mesh (old GUI
% specialMeshText, mappedMeshText).
% Module: gui (private)  |  used by: plateMeshSpecial
nx = round(p.nx); ny = round(p.ny);
if p.tri(1)
    C = reshape(cell2mat(p.outline),[],2); A = 0; if size(C,1) >= 3, A = polyarea(C(:,1),C(:,2)); end
    t = sprintf('Free outline: triangle mesh, element size %g mm, %s (about %d elements; the grid above is not used).',p.tri(2),ternary(p.tri(3) == 1,'MITC3+','MITC3'),round(2.3*A/p.tri(2)^2));
elseif p.quad(1)
    t = sprintf('Quadrilateral outline: %d x %d = %d elements, %d DOF (uniform; grading and the grid snap are not used).',nx,ny,nx*ny,5*(nx + 1)*(ny + 1));
else
    isN = size(p.cutouts,1) == 1 && startsWith(p.cutouts{1,2},'V-notch'); ar = 2*(round(p.map(2)) + round(p.map(3))); if isN, ar = 2*round(p.map(2)) + round(p.map(3)); end
    t = sprintf('Mapped mesh: %d elements, %d DOF (the grid above, nx and ny, is not used while the mapped mesh is on).',ar*round(p.map(4)),5*(ar + isN)*(round(p.map(4)) + 1));
end
end
