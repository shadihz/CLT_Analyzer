function [t,warn] = plateMeshText(p)
% PLATEMESHTEXT  one-line mesh summary of the plate inputs: element count, DOF, element sizes, aspect ratio; the auto modes, free
% outline, four-sided plate and mapped mesh have their own line (plateMeshSpecial); warn = slender elements (old GUI updateMeshInfo).
% Module: gui (private)  |  used by: plateView
warn = false; t = plateMeshSpecial(p);
if ~isempty(t), return; end
nx = round(p.nx); ny = round(p.ny); dx = diff(gradedLines(p.a,nx,p.gr,p.gx)); dy = diff(gradedLines(p.b,ny,p.gr,p.gy));
ar = max(max(dx)/min(dy),max(dy)/min(dx));
t = sprintf('%d x %d = %d elements, %d DOF | element size x %.3g..%.3g mm, y %.3g..%.3g mm | max aspect ratio %.1f',nx,ny,nx*ny,5*(nx+1)*(ny+1),min(dx),max(dx),min(dy),max(dy),ar);
if ar > 5, t = [t ' - slender elements: refine or reduce the grading']; warn = true; end
end
