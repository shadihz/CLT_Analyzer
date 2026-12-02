function o = plateConvText(cv)
% PLATECONVTEXT  report lines of the mesh convergence study (old GUI convText).
% Module: gui (private)  |  used by: modelPlateText
nq = size(cv.val,1);
o = {sprintf('MESH CONVERGENCE STUDY (static, element splitting x%s)',strjoin(string(cv.mult),', x')), ...
    sprintf('meshes %s | elements %s | DOF %s | solve time %.1f s',strjoin(compose('%dx%d',[cv.nx' cv.ny']),'  '),mat2str(cv.nel),mat2str(cv.dof),cv.tt),''};
for k = 1:nq, o = [o plateConvQty(cv,k)]; end %#ok<AGROW>
if ~isempty(cv.note), o{end+1} = ['NOTE: ' cv.note]; end
o = [o {'Accuracy policy: global quantities (deflection, energy) within 2 %, local stresses within 5 % away from singularities.', ...
    'A failure index at a clamped edge, point load, point support or re-entrant corner may never converge: do not quote it.', ...
    'This study covers the DISCRETISATION error only; model-form errors (linear theory, first-order shear, first-ply failure) are separate.'}];
end
